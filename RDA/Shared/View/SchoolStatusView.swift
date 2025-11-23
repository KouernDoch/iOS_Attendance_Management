import SwiftUI
import MapKit
import CoreLocation

struct RealTimeSchoolView: View {
    @StateObject private var tracker = RealTimeSchoolTracker.shared
    
    @StateObject var vm = CenterViewModel()
    
    @State var latitude: Double = 11.575752
    @State var longitude: Double = 104.889410
    
    @State private var position = MapCameraPosition.region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 11.575752, longitude: 104.889410),
            span: MKCoordinateSpan(latitudeDelta: 0.005, longitudeDelta: 0.005)
        )
    )
    
    @State private var showEditSheet = false
    @State private var showPermissionAlert = false
    
    private var schoolCoordinate: CLLocationCoordinate2D {
        tracker.schoolCoordinate
    }
    
    private var radius: Double {
        tracker.radius
    }
    
    var body: some View {
        VStack(spacing: 20) {
            ScrollView{
                
                Map(position: $position) {
                    Annotation("School", coordinate: schoolCoordinate) {
                        ZStack {
                            Circle()
                                .fill(Color.blue.opacity(0.2))
                                .frame(width: CGFloat(radius * 2), height: CGFloat(radius * 2))
                            Circle()
                                .stroke(Color.blue.opacity(0.8), lineWidth: 2)
                                .frame(width: CGFloat(radius * 2), height: CGFloat(radius * 2))
                            Image(systemName: "graduationcap.fill")
                                .foregroundColor(.blue)
                                .font(.title)
                        }
                    }
                    
                    if let userLocation = tracker.userLocation {
                        Annotation("You", coordinate: userLocation) {
                            Image(systemName: "person.circle.fill")
                                .foregroundColor(.red)
                                .font(.title2)
                        }
                    }
                }
                .mapStyle(.standard)
                .frame(height: 350)
                .cornerRadius(15)
                .padding(.horizontal)
                
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Latitude:")
                        Spacer()
                        Text(String(format: "%.6f", schoolCoordinate.latitude))
                    }
                    
                    HStack {
                        Text("Longitude:")
                        Spacer()
                        Text(String(format: "%.6f", schoolCoordinate.longitude))
                    }
                    
                    HStack {
                        Text("Radius: \(Int(radius)) m")
                        Spacer()
                        Slider(value: Binding(
                            get: { self.radius },
                            set: { newValue in
                                tracker.updateSchoolLocation(to: schoolCoordinate, radius: newValue)
                            }
                        ), in: 5...100, step: 1)
                        .frame(width: 150)
                    }
                }
                .padding()
                .background(.ultraThinMaterial)
                .cornerRadius(12)
                .padding(.horizontal)
                
                VStack(spacing: 8) {
                    Text("Distance to School: \(String(format: "%.2f", tracker.distanceToSchool)) m")
                    Text(tracker.isInSchool ? "Inside School Area" : "Outside School Area")
                        .foregroundColor(tracker.isInSchool ? .green : .red)
                }
                .font(.headline)
                .padding(.top)
                
                Spacer()
                
                VStack(spacing: 10) {
                    HStack {
                        Button(action: { showEditSheet = true }) {
                            Label("Edit Location", systemImage: "square.and.pencil")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.gray.opacity(0.2))
                                .cornerRadius(10)
                        }
                        
                        Button(action: {
                            tracker.updateSchoolLocation(to: schoolCoordinate, radius: radius)
                            updateMapPosition()
                        }) {
                            Label("Apply", systemImage: "checkmark.circle.fill")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.blue.gradient)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                        }
                    }
                    
                    Button(action: {
                        if let current = tracker.userLocation {
                            Task{
                                await vm.createCenter(centerName: "New", centerAddress: "PP", longitude: current.longitude, latitude: current.latitude, radius: Int(radius))
                            }
                            tracker.updateSchoolLocation(to: current, radius: radius)
                            updateMapPosition(center: current)
                        } else {
                            showPermissionAlert = true
                        }
                    }) {
                        Label("Set Current Location", systemImage: "location.fill")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green.gradient)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                }
                .padding(.horizontal)
            }
            .fullScreenCover(isPresented: $showEditSheet) {
                EditLocationSheet(
                    latitude: Binding(
                        get: { self.schoolCoordinate.latitude },
                        set: { newValue in
                            let newCoordinate = CLLocationCoordinate2D(latitude: newValue, longitude: self.schoolCoordinate.longitude)
                            tracker.updateSchoolLocation(to: newCoordinate, radius: self.radius)
                        }
                    ),
                    longitude: Binding(
                        get: { self.schoolCoordinate.longitude },
                        set: { newValue in
                            let newCoordinate = CLLocationCoordinate2D(latitude: self.schoolCoordinate.latitude, longitude: newValue)
                            tracker.updateSchoolLocation(to: newCoordinate, radius: self.radius)
                        }
                    ),
                    radius: Binding(
                        get: { self.radius },
                        set: { newValue in
                            tracker.updateSchoolLocation(to: self.schoolCoordinate, radius: newValue)
                        }
                    )
                )
                .presentationDetents([.fraction(0.4)])
            }
            .alert("Location Unavailable", isPresented: $showPermissionAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Unable to access your current location. Please enable location services in Settings.")
            }
            .onAppear {
                updateMapPosition()
            }
        }
    }
    
    private func updateMapPosition(center: CLLocationCoordinate2D? = nil) {
        let centerCoordinate = center ?? schoolCoordinate
        position = .region(
            MKCoordinateRegion(
                center: centerCoordinate,
                span: MKCoordinateSpan(latitudeDelta: 0.005, longitudeDelta: 0.005)
            )
        )
    }
}

struct IdentifiableCoordinate: Identifiable {
    let id = UUID()
    let coordinate: CLLocationCoordinate2D
}

struct EditLocationSheet: View {
    @Binding var latitude: Double
    @Binding var longitude: Double
    @Binding var radius: Double
    
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("School Location")) {
                    HStack {
                        Text("Latitude")
                        Spacer()
                        TextField("Latitude", value: $latitude, format: .number)
                            .multilineTextAlignment(.trailing)
                            .keyboardType(.decimalPad)
                    }
                    HStack {
                        Text("Longitude")
                        Spacer()
                        TextField("Longitude", value: $longitude, format: .number)
                            .multilineTextAlignment(.trailing)
                            .keyboardType(.decimalPad)
                    }
                }
                
                Section(header: Text("Radius")) {
                    HStack {
                        Slider(value: $radius, in: 5...100, step: 1)
                        Text("\(Int(radius)) m")
                            .frame(width: 50)
                    }
                }
            }
            .navigationTitle("Edit School Info")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
