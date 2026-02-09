import SwiftUI
import MapKit

struct LocationPickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    var onSave: (CLLocationCoordinate2D, Double) -> Void
    
    @State private var position: MapCameraPosition = .userLocation(fallback: .automatic)
    @State private var centerCoordinate: CLLocationCoordinate2D?
    @State private var currentRadius: Double = 200.0
    
    var body: some View {
        NavigationStack {
            GeometryReader { proxy in
                ZStack {
                    Map(position: $position)
                        .mapControls {
                            MapUserLocationButton()
                            MapCompass()
                        }
                        .onMapCameraChange(frequency: .continuous) { context in
                            centerCoordinate = context.region.center
                            
                            let mapHeightInMeters = context.region.span.latitudeDelta * 111_000
                            let metersPerPoint = mapHeightInMeters / proxy.size.height
                            let newRadius = metersPerPoint * 100
                            currentRadius = min(max(newRadius, 10), 2000)
                        }
                    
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
                    
                    VStack {
                        Spacer()
                        Text("Zoom to adjust radius")
                            .font(.caption)
                            .padding(8)
                            .background(.ultraThinMaterial)
                            .clipShape(Capsule())
                            .padding(.bottom)
                    }
                }
            }
            .navigationTitle("Pick Location")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        if let coord = centerCoordinate {
                            onSave(coord, currentRadius)
                        }
                        dismiss()
                    }
                }
            }
        }
    }
}
