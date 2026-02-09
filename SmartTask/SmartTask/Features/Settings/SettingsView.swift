//
//  SettingsView.swift
//  SmartTask
//
//  Created by Edouard Belhomme on 22/01/2026.
//

import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(AppContainer.self) private var appContainer
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]
    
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
                Section(header: Text("Profil")) {
                    TextField("Votre Prénom", text: userNameBinding)
                }
                
                Section(header: Text("Mes Lieux Configurés")) {
                    if appContainer.locationManager.savedLocations.isEmpty {
                        Text("Aucun lieu enregistré")
                            .foregroundStyle(.secondary)
                            .font(.footnote)
                    } else {
                        ForEach(appContainer.locationManager.savedLocations) { location in
                            HStack {
                                Image(systemName: location.name == "Personal" ? "house.fill" : "briefcase.fill")
                                    .foregroundStyle(location.name == "Personal" ? Color.Brand.personal : Color.Brand.work)
                                    .frame(width: 30)
                                
                                VStack(alignment: .leading) {
                                    Text(location.name == "Personal" ? "Domicile" : "Travail")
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
                        Label("Modifier sur la carte", systemImage: "map")
                            .font(.subheadline.bold())
                    }
                }
                
                Section(header: Text("Permissions")) {
                    Button {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        Label("Ouvrir les réglages iPhone", systemImage: "gear")
                            .font(.subheadline.bold())
                    }
                    Text("Pour que le Magic Switch fonctionne en fond, choisissez 'Toujours' dans les réglages de localisation.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                Section(header: Text("À propos")) {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Paramètres")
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
        }
    }
    
    private func deleteLocation(at offsets: IndexSet) {
        for index in offsets {
            let location = appContainer.locationManager.savedLocations[index]
            appContainer.locationManager.deleteLocation(name: location.name)
        }
    }
}