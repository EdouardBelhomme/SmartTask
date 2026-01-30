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
    
    var rules: [ContextRule] = [] {
        didSet {
            // Mise à jour asynchrone des geofences sans redémarrer toute la boucle
            Task { await updateGeofences() }
        }
    }
    
    override init() {
        super.init()
        self.authorizationStatus = manager.authorizationStatus
        self.manager.delegate = self
        
        // Initialisation unique du monitor et de la boucle
        Task {
            self.monitor = await CLMonitor("SmartTaskMonitor")
            await startMonitoringLoop()
        }
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        self.authorizationStatus = manager.authorizationStatus
        if authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways {
            Task { await updateGeofences() }
        }
    }
    
    func requestPermission() {
        manager.requestWhenInUseAuthorization()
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
              (authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways) else { return }
        
        // Supprimer les anciens (optionnel selon besoin, ici on simplifie en écrasant)
        for identifier in await monitor.identifiers {
            await monitor.remove(identifier)
        }
        
        for rule in rules {
            let condition = CLMonitor.CircularGeographicCondition(
                center: rule.coordinate,
                radius: rule.radius
            )
            await monitor.add(condition, identifier: rule.name, assuming: .unsatisfied)
        }
    }
    
    private func handleEvent(_ event: CLMonitor.Event) {
        if event.state == .satisfied {
            withAnimation {
                self.currentContext = event.identifier
                AppState.shared.currentContext = event.identifier
                NotificationService.shared.sendContextSwitchNotification(contextName: event.identifier)
            }
        } else if event.state == .unsatisfied {
            if self.currentContext == event.identifier {
                withAnimation {
                    self.currentContext = nil
                    AppState.shared.currentContext = "All"
                }
            }
        }
    }
}