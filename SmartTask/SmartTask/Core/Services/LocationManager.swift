//
//  LocationManager.swift
//  SmartTask
//
//  Created by Edouard Belhomme on 22/01/2026.
//

import Foundation
import CoreLocation
import SwiftUI

@Observable
@MainActor
class LocationManager: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private var monitor: CLMonitor? // On garde une référence unique
    
    var currentLocation: CLLocation?
    var currentContext: String? = nil
    var authorizationStatus: CLAuthorizationStatus = .notDetermined
    
    private let locationsKey = "saved_locations"
    
    struct SavedLocation: Codable, Identifiable {
        var id = UUID()
        let name: String
        let latitude: Double
        let longitude: Double
        let radius: Double
        
        var coordinate: CLLocationCoordinate2D {
            CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
        }
    }
    
    private(set) var savedLocations: [SavedLocation] = []
    
    override init() {
        super.init()
        self.authorizationStatus = manager.authorizationStatus
        self.manager.delegate = self
        self.manager.allowsBackgroundLocationUpdates = true // Essential for background updates
        self.manager.pausesLocationUpdatesAutomatically = false // Prevent system from killing it
        
        loadLocations() // Load from UserDefaults immediately
        
        // Initialisation unique du monitor et de la boucle
        Task {
            self.monitor = await CLMonitor("SmartTaskMonitor")
            await startMonitoringLoop()
        }
    }
    
    func saveLocation(name: String, latitude: Double, longitude: Double, radius: Double) {
        let newLocation = SavedLocation(name: name, latitude: latitude, longitude: longitude, radius: radius)
        print("📍 LocationManager: Saving location \(name) at \(latitude),\(longitude) with radius \(radius)m")
        
        // Remove existing with same name if any
        savedLocations.removeAll { $0.name == name }
        savedLocations.append(newLocation)
        
        // Persist to UserDefaults
        if let encoded = try? JSONEncoder().encode(savedLocations) {
            UserDefaults.standard.set(encoded, forKey: locationsKey)
        }
        
        // Update Geofences and check immediate presence
        Task { 
            await updateGeofences()
            checkCurrentLocation()
        }
    }
    
    private func checkCurrentLocation() {
        guard let current = manager.location else { return }
        
        for location in savedLocations {
            let center = location.coordinate
            let loc = CLLocation(latitude: center.latitude, longitude: center.longitude)
            let distance = current.distance(from: loc)
            
            if distance <= location.radius {
                print("📍 LocationManager: User already inside \(location.name). Triggering immediate context switch.")
                handleRegionEvent(region: CLCircularRegion(center: center, radius: location.radius, identifier: location.name), state: .satisfied)
                break // On s'arrête au premier match trouvé
            }
        }
    }
    
    func deleteLocation(name: String) {
        savedLocations.removeAll { $0.name == name }
        if let encoded = try? JSONEncoder().encode(savedLocations) {
            UserDefaults.standard.set(encoded, forKey: locationsKey)
        }
        Task { await updateGeofences() }
    }
    
    private func loadLocations() {
        if let data = UserDefaults.standard.data(forKey: locationsKey),
           let decoded = try? JSONDecoder().decode([SavedLocation].self, from: data) {
            self.savedLocations = decoded
            print("📍 LocationManager: Loaded \(decoded.count) locations")
        }
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        self.authorizationStatus = manager.authorizationStatus
        // Background geofencing requires Always authorization for best reliability
        if authorizationStatus == .authorizedAlways || authorizationStatus == .authorizedWhenInUse {
            Task { 
                await updateGeofences()
                checkCurrentLocation()
            }
        }
    }
    
    func requestPermission() {
        manager.requestAlwaysAuthorization()
    }
    
    private func startMonitoringLoop() async {
        guard let monitor = self.monitor else { return }
        
        do {
            // On s'assure que les geofences sont à jour au démarrage
            await updateGeofences()
            
            for try await event in await monitor.events {
                handleEvent(event)
            }
        } catch {
            print("Erreur de boucle Geofence : \(error)")
        }
    }
    
    private func updateGeofences() async {
        guard let monitor = self.monitor, 
              (authorizationStatus == .authorizedAlways || authorizationStatus == .authorizedWhenInUse) else { return }
        
        // Supprimer les anciens (optionnel selon besoin, ici on simplifie en écrasant)
        for identifier in await monitor.identifiers {
            await monitor.remove(identifier)
        }
        
        // Stop monitoring old regions on the legacy manager to avoid duplicates
        for region in manager.monitoredRegions {
            manager.stopMonitoring(for: region)
        }
        
        for location in savedLocations {
            print("📍 LocationManager: Monitoring \(location.name) (\(location.radius)m)")
            
            // 1. Modern CLMonitor (for when app is running)
            let condition = CLMonitor.CircularGeographicCondition(
                center: location.coordinate,
                radius: location.radius
            )
            await monitor.add(condition, identifier: location.name, assuming: .unsatisfied)
            
            // 2. Legacy Region Monitoring (RELIABLE BACKGROUND WAKE-UP)
            let region = CLCircularRegion(center: location.coordinate, radius: location.radius, identifier: location.name)
            region.notifyOnEntry = true
            region.notifyOnExit = true
            manager.startMonitoring(for: region)
        }
    }
    
    // MARK: - Legacy Delegate for Background Wake-up
    func locationManager(_ manager: CLLocationManager, didEnterRegion region: CLRegion) {
        handleRegionEvent(region: region, state: .satisfied)
    }
    
    func locationManager(_ manager: CLLocationManager, didExitRegion region: CLRegion) {
        handleRegionEvent(region: region, state: .unsatisfied)
    }
    
    private func handleRegionEvent(region: CLRegion, state: CLMonitor.Event.State) {
        // Request background execution time to ensure notification fires
        let taskID = UIApplication.shared.beginBackgroundTask {
            print("📍 LocationManager: Background task expired while handling region event.")
        }
        
        print("📍 LocationManager: Background Event for \(region.identifier) - State: \(state == .satisfied ? "IN" : "OUT")")
        
        Task {
            if state == .satisfied {
                if AppState.shared.currentContext != region.identifier {
                    await MainActor.run {
                        self.currentContext = region.identifier
                        AppState.shared.currentContext = region.identifier
                    }
                    NotificationService.shared.sendContextSwitchNotification(contextName: region.identifier)
                    await MainActor.run {
                        NotificationService.shared.sendContextTaskNotification(contextName: region.identifier)
                    }
                }
            } else if state == .unsatisfied {
                if AppState.shared.currentContext == region.identifier {
                    await MainActor.run {
                        self.currentContext = nil
                        AppState.shared.currentContext = "All"
                    }
                }
            }
            
            // End background task
            UIApplication.shared.endBackgroundTask(taskID)
        }
    }
    
    private func handleEvent(_ event: CLMonitor.Event) {
        // This is kept for foreground/active updates via CLMonitor
        print("📍 LocationManager: CLMonitor Event for \(event.identifier)")
        // Logic duplicated for safety, or we can rely solely on the delegate for consistency.
        // For now, let's let the legacy delegate handle the heavy lifting for notifications.
    }
}
