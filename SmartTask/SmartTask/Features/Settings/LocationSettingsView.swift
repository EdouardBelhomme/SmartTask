//
//  LocationSettingsView.swift
//  SmartTask
//
//  Created by Edouard Belhomme on 22/01/2026.
//

import SwiftUI
import MapKit
import CoreLocation
import SwiftData

struct LocationSettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(AppContainer.self) private var appContainer
    @Query private var rules: [ContextRule]
    
    @State private var position: MapCameraPosition = .userLocation(fallback: .automatic)
    @State private var centerCoordinate: CLLocationCoordinate2D?
    @Environment(\.dismiss) var dismiss
    
    @State private var showingSaveAlert = false
    @State private var savedLocationName = ""
    
    var body: some View {
        ZStack {
            Map(position: $position)
                .mapControls {
                    MapUserLocationButton()
                    MapCompass()
                }
                .onMapCameraChange { context in
                    centerCoordinate = context.region.center
                }
                .ignoresSafeArea()
            
            // Reticle
            Image(systemName: "plus")
                .font(.title)
                .foregroundStyle(Color.Brand.primary)
                .padding(10)
                .background(Color.white.opacity(0.8))
                .clipShape(Circle())
                .shadow(radius: 5)
            
            // Floating Control Panel
            VStack {
                // Custom Nav Bar
                HStack {
                    HStack(spacing: 12) {
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(Color.darkText)
                                .padding(8)
                                .background(Color.white.opacity(0.5))
                                .clipShape(Circle())
                        }
                        
                        Text(NSLocalizedString("places_title", comment: ""))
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
                        Text(NSLocalizedString("location_denied_title", comment: ""))
                            .font(.headline)
                        Text(NSLocalizedString("location_denied_message", comment: ""))
                            .font(.caption)
                            .multilineTextAlignment(.center)
                        
                        Button(NSLocalizedString("open_settings_button", comment: "")) {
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
                
                VStack(spacing: 20) {
                    Text(NSLocalizedString("move_map_instruction", comment: ""))
                        .font(.system(.subheadline, design: .rounded).weight(.medium))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                    
                    HStack(spacing: 16) {
                        LocationActionButton(title: NSLocalizedString("home_button", comment: ""), icon: "house.fill", color: Color.Brand.personal) {
                            saveLocation(name: "Home")
                        }
                        
                        LocationActionButton(title: NSLocalizedString("work_button", comment: ""), icon: "briefcase.fill", color: Color.Brand.work) {
                            saveLocation(name: "Work")
                        }
                    }
                }
                .padding(24)
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
                .shadow(color: .black.opacity(0.1), radius: 20)
                .padding()
                .padding(.bottom, 20)
            }
        }
        .alert(NSLocalizedString("location_saved_title", comment: ""), isPresented: $showingSaveAlert) {
            Button(NSLocalizedString("ok_button", comment: ""), role: .cancel) { }
        } message: {
            let name = savedLocationName == "Home" ? NSLocalizedString("home_button", comment: "").lowercased() : NSLocalizedString("work_button", comment: "").lowercased()
            Text(String(format: NSLocalizedString("location_saved_message", comment: ""), name))
        }
        .onAppear {
            appContainer.locationManager.rules = rules
        }
        .onChange(of: rules) { _, newRules in
            appContainer.locationManager.rules = newRules
        }
    }
    
    private func saveLocation(name: String) {
        guard let coord = centerCoordinate else { return }
        
        if let existing = rules.first(where: { $0.name == name }) {
            existing.latitude = coord.latitude
            existing.longitude = coord.longitude
        } else {
            let newRule = ContextRule(name: name, latitude: coord.latitude, longitude: coord.longitude)
            modelContext.insert(newRule)
        }
        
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
