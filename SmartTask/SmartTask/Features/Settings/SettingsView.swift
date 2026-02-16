//
//  SettingsView.swift
//  SmartTask
//
//  Created by Edouard Belhomme on 22/01/2026.
//

import SwiftUI
import SwiftData
import WidgetKit

struct SettingsView: View {
    @Environment(AppContainer.self) private var appContainer
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]
    @AppStorage("selectedTheme", store: UserDefaults(suiteName: "group.com.belhomme.SmartTask")) private var selectedTheme: String = AppTheme.terracotta.rawValue
    
    @State private var showingLocations = false
    @Environment(\.dismiss) var dismiss
    
    private var userNameBinding: Binding<String> {
        Binding(
            get: { profiles.first?.name ?? "" },
            set: { newValue in
                if let profile = profiles.first {
                    profile.name = newValue
                } else {
                    let newProfile = UserProfile(name: newValue)
                    modelContext.insert(newProfile)
                }
            }
        )
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text(LocalizedStringKey("settings_profile_section"))) {
                    TextField(LocalizedStringKey("settings_name_placeholder"), text: userNameBinding)
                }
                
                Section(header: Text(LocalizedStringKey("settings_theme_section"))) {
                    ForEach(AppTheme.allCases) { theme in
                        Button(action: {
                            withAnimation {
                                selectedTheme = theme.rawValue
                            }
                        }) {
                            HStack {
                                Circle()
                                    .fill(theme.primary)
                                    .frame(width: 20, height: 20)
                                Text(theme.localizedName)
                                    .foregroundStyle(Color.primary)
                                Spacer()
                                if selectedTheme == theme.rawValue {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(theme.primary)
                                        .fontWeight(.bold)
                                }
                            }
                        }
                    }
                }
                
                Section(header: Text(LocalizedStringKey("settings_places_section"))) {
                    if appContainer.locationManager.savedLocations.isEmpty {
                        Text(LocalizedStringKey("settings_no_places"))
                            .foregroundStyle(.secondary)
                            .font(.footnote)
                    } else {
                        ForEach(appContainer.locationManager.savedLocations) { location in
                            HStack {
                                Image(systemName: location.name == "Personal" ? "house.fill" : "briefcase.fill")
                                    .foregroundStyle(location.name == "Personal" ? Color.Brand.personal : Color.Brand.work)
                                    .frame(width: 30)
                                
                                VStack(alignment: .leading) {
                                    Text(location.name == "Personal" ? LocalizedStringKey("settings_personal_label") : LocalizedStringKey("settings_work_label"))
                                        .font(.headline)
                                    Text("\(location.latitude, specifier: "%.4f"), \(location.longitude, specifier: "%.4f")")
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .onDelete(perform: deleteLocation)
                    }
                    
                    Button {
                        showingLocations = true
                    } label: {
                        Label(LocalizedStringKey("settings_edit_map_button"), systemImage: "map")
                            .font(.subheadline.bold())
                    }
                }
                
                Section(header: Text(LocalizedStringKey("settings_permissions_section"))) {
                    Button {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        Label(LocalizedStringKey("settings_open_iphone_settings"), systemImage: "gear")
                            .font(.subheadline.bold())
                    }
                    Text(LocalizedStringKey("settings_background_location_tip"))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                Section(header: Text(LocalizedStringKey("settings_about_section"))) {
                    HStack {
                        Text(LocalizedStringKey("settings_version_label"))
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle(LocalizedStringKey("settings_profile_section")) // Or "Settings", reusing profile section title for now or add specific key
            .toolbar {
                Button("OK") {
                    if let profile = profiles.first, profile.name.isEmpty {
                        profile.name = "Utilisateur"
                    }
                    dismiss()
                }
            }
            .sheet(isPresented: $showingLocations) {
                LocationSettingsView()
            }
            .onChange(of: selectedTheme) { _, _ in
                WidgetCenter.shared.reloadAllTimelines()
            }
        }
    }
    
    private func deleteLocation(at offsets: IndexSet) {
        for index in offsets {
            let location = appContainer.locationManager.savedLocations[index]
            appContainer.locationManager.deleteLocation(name: location.name)
        }
    }
}