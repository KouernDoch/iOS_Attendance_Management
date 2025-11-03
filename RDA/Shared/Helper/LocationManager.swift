import Foundation
import CoreLocation
import SwiftUI
import MapKit

class RealTimeSchoolTracker: NSObject, ObservableObject, CLLocationManagerDelegate {
    // Singleton instance - ADD THIS LINE
    static let shared = RealTimeSchoolTracker()
    
    private let locationManager = CLLocationManager()
    
    @Published var userLocation: CLLocationCoordinate2D?
    @Published var isInSchool = false
    @Published var distanceToSchool: Double = 0
    
    // Make these published properties so they can be updated from the UI
    @Published var schoolCoordinate = CLLocationCoordinate2D(latitude: 11.575752, longitude: 104.889410)
    @Published var radius: Double = 25
    
    // Make initializer private for singleton - CHANGE THIS
    private override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBestForNavigation
        locationManager.distanceFilter = kCLDistanceFilterNone
        locationManager.requestAlwaysAuthorization()
        locationManager.startUpdatingLocation()
        
        // Load saved values if they exist
        loadSavedLocation()
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let newLocation = locations.last else { return }
        
        let schoolLocation = CLLocation(latitude: schoolCoordinate.latitude, longitude: schoolCoordinate.longitude)
        let distance = newLocation.distance(from: schoolLocation)
        let inside = distance <= radius
        
        DispatchQueue.main.async {
            self.userLocation = newLocation.coordinate
            self.distanceToSchool = distance
            self.isInSchool = inside
            
            print(String(format: "Distance to school: %.2f m → %@", distance, inside ? "INSIDE" : "OUTSIDE"))
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Location error: \(error.localizedDescription)")
    }
    
    func updateSchoolLocation(to newCoordinate: CLLocationCoordinate2D, radius: Double) {
        DispatchQueue.main.async {
            self.schoolCoordinate = newCoordinate
            self.radius = radius
            
            // Save to UserDefaults for persistence
            self.saveLocation()
            
            print("School location updated → \(newCoordinate.latitude), \(newCoordinate.longitude), radius: \(radius)")
            
            // Recalculate current status with new coordinates
            if let userLocation = self.userLocation {
                let schoolLocation = CLLocation(latitude: newCoordinate.latitude, longitude: newCoordinate.longitude)
                let userCLLocation = CLLocation(latitude: userLocation.latitude, longitude: userLocation.longitude)
                let distance = userCLLocation.distance(from: schoolLocation)
                self.distanceToSchool = distance
                self.isInSchool = distance <= radius
            }
        }
    }
    
    private func saveLocation() {
        let defaults = UserDefaults.standard
        defaults.set(schoolCoordinate.latitude, forKey: "schoolLatitude")
        defaults.set(schoolCoordinate.longitude, forKey: "schoolLongitude")
        defaults.set(radius, forKey: "schoolRadius")
        // Add synchronization to ensure data is saved immediately
        defaults.synchronize()
    }
    
    private func loadSavedLocation() {
        let defaults = UserDefaults.standard
        if defaults.object(forKey: "schoolLatitude") != nil {
            let latitude = defaults.double(forKey: "schoolLatitude")
            let longitude = defaults.double(forKey: "schoolLongitude")
            let savedRadius = defaults.double(forKey: "schoolRadius")
            
            self.schoolCoordinate = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
            self.radius = savedRadius > 0 ? savedRadius : 25
        }
    }
    
    // Add this method to force recalculate status
    func recalculateStatus() {
        guard let userLocation = self.userLocation else { return }
        
        let schoolLocation = CLLocation(latitude: schoolCoordinate.latitude, longitude: schoolCoordinate.longitude)
        let userCLLocation = CLLocation(latitude: userLocation.latitude, longitude: userLocation.longitude)
        let distance = userCLLocation.distance(from: schoolLocation)
        
        self.distanceToSchool = distance
        self.isInSchool = distance <= radius
    }
}
