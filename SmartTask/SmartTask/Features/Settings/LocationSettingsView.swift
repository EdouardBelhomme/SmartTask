//
//  LocationSettingsView.swift
//  SmartTask
//
//  Created by Edouard Belhomme on 22/01/2026.
//

import SwiftUI
import MapKit
import CoreLocation

struct LocationSettingsView: View {
    @Environment(AppContainer.self) private var appContainer
    // No more SwiftData Query
    
    @State private var position: MapCameraPosition = .userLocation(fallback: .automatic)
    @State private var centerCoordinate: CLLocationCoordinate2D? = CLLocationCoordinate2D(latitude: 48.8566, longitude: 2.3522)
    @State private var currentRadius: Double = 200.0 // Dynamic radius
    @Environment(\.dismiss) var dismiss
    
    @State private var showingSaveAlert = false
    @State private var savedLocationName = ""
    
    var body: some View {
        GeometryReader { proxy in
            ZStack {
                Map(position: $position)
                    .mapControls {
                        MapUserLocationButton()
                        MapCompass()
                    }
                    .onMapCameraChange(frequency: .continuous) { context in
                        centerCoordinate = context.region.center
                        
                        // Calculate radius based on zoom (latitude delta)
                        let mapHeightInMeters = context.region.span.latitudeDelta * 111_000
                        let metersPerPoint = mapHeightInMeters / proxy.size.height
                        let newRadius = metersPerPoint * 100
                        
                        // Clamp to reasonable values (10m to 2000m)
                        currentRadius = min(max(newRadius, 10), 2000)
                    }
                    .ignoresSafeArea()
                
                // Zone Visual Feedback
                ZStack {
                    Circle()
                        .fill(Color.Brand.primary.opacity(0.15))
                        .stroke(Color.Brand.primary.opacity(0.5), lineWidth: 2)
                        .frame(width: 200, height: 200)
                        .allowsHitTesting(false)
                    
                    VStack {
                        Image(systemName: "plus")
                            .font(.title)
                            .foregroundStyle(Color.Brand.primary)
                        
                        Text("\(Int(currentRadius)) m")
                            .font(.caption.bold())
                            .foregroundStyle(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.black.opacity(0.6))
                            .clipShape(Capsule())
                            .offset(y: 40)
                    }
                }
                
                // Floating Control Panel
                VStack {
                    HStack {
                        HStack(spacing: 12) {
                            Button {
                                dismiss()
                            } label: {
                                Image(systemName: "xmark")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundStyle(Color.darkText)
                                    .padding(8)
                                    .background(Color.cardBackground.opacity(0.5))
                                    .clipShape(Circle())
                            }
                            
                            Text(LocalizedStringKey("location_settings_places_title"))
                                .font(.system(.subheadline, design: .rounded).weight(.bold))
                        }
                        .padding(.leading, 8)
                        .padding(.trailing, 16)
                        .padding(.vertical, 8)
                        .background(.ultraThinMaterial)
                        .clipShape(Capsule())
                        
                        Spacer()
                    }
                    .padding()
                    
                    if appContainer.locationManager.authorizationStatus == .denied || appContainer.locationManager.authorizationStatus == .restricted {
                        VStack(spacing: 8) {
                            Text(LocalizedStringKey("location_settings_access_denied"))
                                .font(.headline)
                            Text(LocalizedStringKey("location_settings_access_denied_desc"))
                                .font(.caption)
                                .multilineTextAlignment(.center)
                            
                            Button(LocalizedStringKey("location_settings_open_settings")) {
                                if let url = URL(string: UIApplication.openSettingsURLString) {
                                    UIApplication.shared.open(url)
                                }
                            }
                            .font(.caption.bold())
                            .padding(.top, 4)
                        }
                        .padding()
                        .background(.red.opacity(0.9))
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .padding(.horizontal)
                    }
                    
                    Spacer()
                    
                    VStack(spacing: 12) {
                        Text(LocalizedStringKey("location_settings_move_map_hint"))
                            .font(.system(.caption, design: .rounded).weight(.medium))
                            .foregroundStyle(.secondary)
                        
                        HStack(spacing: 16) {
                                                    LocationActionButton(title: String(localized: "location_settings_home"), icon: "house.fill", color: Color.Brand.personal) {
                                                        saveLocation(name: "Personal")
                                                    }                            
                            LocationActionButton(title: String(localized: "location_settings_work"), icon: "briefcase.fill", color: Color.Brand.work) {
                                saveLocation(name: "Work")
                            }
                        }
                    }
                    .padding(16)
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .shadow(color: .black.opacity(0.1), radius: 20)
                    .padding()
                }
            }
            .alert(LocalizedStringKey("location_settings_saved_alert_title"), isPresented: $showingSaveAlert) {
                Button("OK", role: .cancel) { }
                    } message: {
                        Text(savedLocationName == "Personal" ? LocalizedStringKey("location_settings_saved_alert_message_home") : LocalizedStringKey("location_settings_saved_alert_message_work"))
                    }        } // End GeometryReader
    } // End Body
    
    private func saveLocation(name: String) {
        guard let coord = centerCoordinate else { return }
        
        // Save via LocationManager (UserDefaults)
        appContainer.locationManager.saveLocation(name: name, latitude: coord.latitude, longitude: coord.longitude, radius: currentRadius)
        
        savedLocationName = name
        showingSaveAlert = true
        hapticFeedback()
    }
    
    private func hapticFeedback() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
}

struct LocationActionButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                Text(title)
                    .font(.system(.caption, design: .rounded).weight(.bold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(color.opacity(0.1))
            .foregroundStyle(color)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .strokeBorder(color.opacity(0.2), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}
