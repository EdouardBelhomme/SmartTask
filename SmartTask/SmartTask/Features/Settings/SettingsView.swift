//
//  SettingsView.swift
//  SmartTask
//
//  Created by Edouard Belhomme on 22/01/2026.
//

import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var rules: [ContextRule]
    
    @AppStorage("userName") private var userName: String = ""
    @State private var showingLocations = false
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Profil")) {
                    TextField("Votre Prénom", text: $userName)
                }
                
                Section(header: Text("Mes Lieux Configurés")) {
                    if rules.isEmpty {
                        Text("Aucun lieu enregistré")
                            .foregroundStyle(.secondary)
                            .font(.footnote)
                    } else {
                        ForEach(rules) { rule in
                            HStack {
                                Image(systemName: rule.name == "Home" ? "house.fill" : "briefcase.fill")
                                    .foregroundStyle(rule.name == "Home" ? Color.Brand.personal : Color.Brand.work)
                                    .frame(width: 30)
                                
                                VStack(alignment: .leading) {
                                    Text(rule.name == "Home" ? "Domicile" : "Travail")
                                        .font(.headline)
                                    Text("\(rule.latitude, specifier: "%.4f"), \(rule.longitude, specifier: "%.4f")")
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .onDelete(perform: deleteRules)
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
                    if userName.isEmpty { userName = "Utilisateur" }
                    dismiss()
                }
            }
            .sheet(isPresented: $showingLocations) {
                LocationSettingsView()
                    .environment(\.modelContext, modelContext)
            }
        }
    }
    
    private func deleteRules(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(rules[index])
        }
    }
}