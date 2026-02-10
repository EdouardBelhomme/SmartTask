import SwiftUI
import CoreLocation

struct LocationDefinitionView: View {
    @Environment(LocationManager.self) private var locationManager
    
    @State private var showingMap = false
    @State private var locationToEdit: String?
    @State private var homeCoordinate: CLLocationCoordinate2D?
    @State private var workCoordinate: CLLocationCoordinate2D?
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Image(systemName: "map.fill")
                .font(.system(size: 60))
                .foregroundStyle(Color.Brand.primary)
                .padding()
                .background(
                    Circle()
                        .fill(.white.opacity(0.5))
                        .blur(radius: 5)
                )
                .shadow(color: Color.Brand.primary.opacity(0.2), radius: 10, x: 0, y: 5)
            
            Text("location_def_title")
                .font(.App.title)
                .foregroundStyle(Color.darkText)
            
            Text("location_def_desc")
                .font(.App.body)
                .foregroundStyle(Color.softText)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            VStack(spacing: 16) {
                LocationCard(
                    icon: "house.fill",
                    title: String(localized: "location_def_home_card"),
                    color: Color.Brand.personal,
                    subtitle: homeCoordinate != nil ? coordinateString(for: homeCoordinate!) : nil
                ) {
                    locationToEdit = "Personal"
                    showingMap = true
                }
                
                LocationCard(
                    icon: "briefcase.fill",
                    title: String(localized: "location_def_work_card"),
                    color: Color.Brand.work,
                    subtitle: workCoordinate != nil ? coordinateString(for: workCoordinate!) : nil
                ) {
                    locationToEdit = "Work"
                    showingMap = true
                }
            }
            .padding(.horizontal)
            
            Spacer()
            
            // Content spacer for floating button
            Color.clear.frame(height: 100)
        }
        .sheet(isPresented: $showingMap) {
            LocationPickerSheet { coordinate, radius in
                if let name = locationToEdit {
                    saveLocation(coordinate: coordinate, radius: radius, as: name)
                }
            }
        }
    }
    
    private func coordinateString(for coordinate: CLLocationCoordinate2D) -> String {
        String(format: "%.4f, %.4f", coordinate.latitude, coordinate.longitude)
    }
    
    private func saveLocation(coordinate: CLLocationCoordinate2D, radius: Double, as name: String) {
        if name == "Personal" {
            homeCoordinate = coordinate
        } else if name == "Work" {
            workCoordinate = coordinate
        }
        
        // Save to LocationManager for persistence
        locationManager.saveLocation(
            name: name,
            latitude: coordinate.latitude,
            longitude: coordinate.longitude,
            radius: radius
        )
    }
}

struct LocationCard: View {
    let icon: String
    let title: String
    let color: Color
    var subtitle: String? = nil
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(color)
                    .clipShape(Circle())
                
                VStack(alignment: .leading) {
                    Text(title)
                        .font(.App.title2)
                        .foregroundStyle(Color.darkText)
                    
                    if let subtitle {
                        Text(subtitle)
                            .font(.caption)
                            .foregroundStyle(Color.softText)
                    }
                }
                
                Spacer()
                
                Image(systemName: subtitle != nil ? "checkmark.circle.fill" : "plus.circle")
                    .font(.title2)
                    .foregroundStyle(subtitle != nil ? Color.Brand.secondary : Color.softText)
            }
            .padding()
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
        }
    }
}
