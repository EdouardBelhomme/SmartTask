//
//  ContextRule.swift
//  SmartTask
//
//  Created by BMad Agent on 28/01/2026.
//

import Foundation
import SwiftData
import CoreLocation

@Model
final class ContextRule {
    @Attribute(.unique) var id: UUID
    var name: String // "Home", "Work", etc.
    var latitude: Double
    var longitude: Double
    var radius: Double // in meters
    
    init(id: UUID = UUID(), name: String, latitude: Double, longitude: Double, radius: Double = 200.0) {
        self.id = id
        self.name = name
        self.latitude = latitude
        self.longitude = longitude
        self.radius = radius
    }
    
    var coordinate: CLLocationCoordinate2D {
        get { CLLocationCoordinate2D(latitude: latitude, longitude: longitude) }
        set {
            latitude = newValue.latitude
            longitude = newValue.longitude
        }
    }
}
