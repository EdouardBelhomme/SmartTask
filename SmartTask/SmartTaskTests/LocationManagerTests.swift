//
//  LocationManagerTests.swift
//  SmartTaskTests
//
//  Created by Edouard Belhomme on 16/02/2026.
//

import CoreLocation
import Foundation
import Testing

@testable import SmartTask

@MainActor
struct LocationManagerTests {

    @Test
    func location_persistence_save() async {
        let manager = LocationManager(
            monitorName: "TestMonitorSave\(Int.random(in: 1000...9999))", startMonitoring: false)
        let name = "Test Location"
        let lat = 48.8566
        let lon = 2.3522
        let radius = 100.0

        manager.saveLocation(name: name, latitude: lat, longitude: lon, radius: radius)

        #expect(manager.savedLocations.count >= 1)
        #expect(manager.savedLocations.contains { $0.name == name })

        let savedData = UserDefaults.standard.data(forKey: "saved_locations")
        #expect(savedData != nil)

        if let data = savedData,
            let decoded = try? JSONDecoder().decode(
                [LocationManager.SavedLocation].self, from: data)
        {
            #expect(decoded.contains { $0.name == name })
        }
    }

    @Test
    func location_persistence_delete() async {
        let manager = LocationManager(
            monitorName: "TestMonitorDelete\(Int.random(in: 1000...9999))", startMonitoring: false)
        let name = "Delete Me"

        manager.saveLocation(name: name, latitude: 0, longitude: 0, radius: 50)
        #expect(manager.savedLocations.contains { $0.name == name })

        manager.deleteLocation(name: name)

        #expect(!manager.savedLocations.contains { $0.name == name })

        if let data = UserDefaults.standard.data(forKey: "saved_locations"),
            let decoded = try? JSONDecoder().decode(
                [LocationManager.SavedLocation].self, from: data)
        {
            #expect(!decoded.contains { $0.name == name })
        }
    }

    @Test
    func location_coordinate_computed_property() {
        let loc = LocationManager.SavedLocation(
            name: "Paris", latitude: 48.8566, longitude: 2.3522, radius: 100)

        #expect(abs(loc.coordinate.latitude - 48.8566) < 0.0001)
        #expect(abs(loc.coordinate.longitude - 2.3522) < 0.0001)
    }
}
