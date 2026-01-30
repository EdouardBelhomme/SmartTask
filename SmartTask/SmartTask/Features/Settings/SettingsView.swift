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
    @AppStorage("userName") private var userName: String = "Edouard"
    @State private var showingLocations = false
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text(LocalizedStringKey("profile_section"))) {
                    TextField(LocalizedStringKey("name_placeholder"), text: $userName)
                }
                
                Section(header: Text(LocalizedStringKey("places_section"))) {
                    if rules.isEmpty {
                        Text(LocalizedStringKey("no_places_saved"))
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(rules) { rule in
                            HStack {
                                Image(systemName: rule.name == "Home" ? "house.fill" : "briefcase.fill")
                                    .foregroundStyle(rule.name == "Home" ? Color.Brand.personal : Color.Brand.work)
                                VStack(alignment: .leading) {
                                    Text(rule.name == "Home" ? LocalizedStringKey("home_button") : LocalizedStringKey("work_button"))
                                        .font(.headline)
                                }
                            }
                        }
                        .onDelete(perform: deleteRules)
                    }
                    
                    Button {
                        showingLocations = true
                    } label: {
                        Label(LocalizedStringKey("configure_places_button"), systemImage: "map")
                    }
                }
                
                Section(header: Text(LocalizedStringKey("permissions_section"))) {
                    Button {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        Label(LocalizedStringKey("open_settings_button"), systemImage: "gear")
                    }
                }
            }
            .navigationTitle(LocalizedStringKey("settings_button"))
            .toolbar {
                Button(LocalizedStringKey("ok_button")) {
                    dismiss()
                }
            }
            .sheet(isPresented: $showingLocations) {
                LocationSettingsView()
            }
        }
    }
    
    private func deleteRules(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(rules[index])
        }
    }
}