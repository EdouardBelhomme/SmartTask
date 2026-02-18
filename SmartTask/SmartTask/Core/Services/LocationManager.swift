//
//  LocationManager.swift
//  SmartTask
//
//  Created by Edouard Belhomme on 22/01/2026.
//

import CoreLocation
import Foundation
import SwiftUI

@Observable
@MainActor
/// Manager responsible for User Location and Geofencing.
/// Uses `CLMonitor` for low-power background monitoring of circular regions.
class LocationManager: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private var monitor: CLMonitor?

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

    private let monitorName: String

    init(monitorName: String = "SmartTaskMonitor", startMonitoring: Bool = true) {
        self.monitorName = monitorName
        super.init()
        self.authorizationStatus = manager.authorizationStatus
        self.manager.delegate = self
        self.manager.allowsBackgroundLocationUpdates = true
        self.manager.pausesLocationUpdatesAutomatically = false

        loadLocations()

        if startMonitoring {
            Task {
                self.monitor = await CLMonitor(monitorName)
                await startMonitoringLoop()
            }
        }
    }

    /// Persists a new geofence location and starts monitoring it.
    ///
    /// - Parameters:
    ///   - name: The unique identifier for the location (e.g. "Work").
    ///   - latitude: Geographical latitude.
    ///   - longitude: Geographical longitude.
    ///   - radius: Radius of the geofence in meters.
    func saveLocation(name: String, latitude: Double, longitude: Double, radius: Double) {
        let newLocation = SavedLocation(
            name: name, latitude: latitude, longitude: longitude, radius: radius)
        print(
            "📍 LocationManager: Saving location \(name) at \(latitude),\(longitude) with radius \(radius)m"
        )

        savedLocations.removeAll { $0.name == name }
        savedLocations.append(newLocation)

        if let encoded = try? JSONEncoder().encode(savedLocations) {
            UserDefaults.standard.set(encoded, forKey: locationsKey)
        }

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
                print(
                    "📍 LocationManager: User already inside \(location.name). Triggering immediate context switch."
                )
                handleRegionEvent(
                    region: CLCircularRegion(
                        center: center, radius: location.radius, identifier: location.name),
                    state: .satisfied)
                break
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
            let decoded = try? JSONDecoder().decode([SavedLocation].self, from: data)
        {
            self.savedLocations = decoded
            print("📍 LocationManager: Loaded \(decoded.count) locations")
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        self.authorizationStatus = manager.authorizationStatus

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

    /// Starts the background monitoring loop for `CLMonitor` events.
    private func startMonitoringLoop() async {
        guard let monitor = self.monitor else { return }

        do {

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
            authorizationStatus == .authorizedAlways || authorizationStatus == .authorizedWhenInUse
        else { return }

        for identifier in await monitor.identifiers {
            await monitor.remove(identifier)
        }

        for region in manager.monitoredRegions {
            manager.stopMonitoring(for: region)
        }

        for location in savedLocations {
            print("📍 LocationManager: Monitoring \(location.name) (\(location.radius)m)")

            let condition = CLMonitor.CircularGeographicCondition(
                center: location.coordinate,
                radius: location.radius
            )
            await monitor.add(condition, identifier: location.name, assuming: .unsatisfied)

            let region = CLCircularRegion(
                center: location.coordinate, radius: location.radius, identifier: location.name)
            region.notifyOnEntry = true
            region.notifyOnExit = true
            manager.startMonitoring(for: region)
        }
    }

    func locationManager(_ manager: CLLocationManager, didEnterRegion region: CLRegion) {
        handleRegionEvent(region: region, state: .satisfied)
    }

    func locationManager(_ manager: CLLocationManager, didExitRegion region: CLRegion) {
        handleRegionEvent(region: region, state: .unsatisfied)
    }

    private func handleRegionEvent(region: CLRegion, state: CLMonitor.Event.State) {

        #if !WIDGET
            let taskID = UIApplication.shared.beginBackgroundTask {
                print("📍 LocationManager: Background task expired while handling region event.")
            }
        #endif

        print(
            "📍 LocationManager: Background Event for \(region.identifier) - State: \(state == .satisfied ? "IN" : "OUT")"
        )

        Task {
            #if !WIDGET
                if state == .satisfied {
                    if AppState.shared.currentContext != region.identifier {
                        await MainActor.run {
                            self.currentContext = region.identifier
                            AppState.shared.currentContext = region.identifier
                        }
                        NotificationService.shared.sendContextSwitchNotification(
                            contextName: region.identifier)
                        await MainActor.run {
                            NotificationService.shared.sendContextTaskNotification(
                                contextName: region.identifier)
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

                UIApplication.shared.endBackgroundTask(taskID)
            #endif
        }
    }

    private func handleEvent(_ event: CLMonitor.Event) {

        print("📍 LocationManager: CLMonitor Event for \(event.identifier)")

    }
}
