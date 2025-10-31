//import Foundation
//import CoreLocation
//import SwiftUI
//
//class RealTimeSchoolTracker: NSObject, ObservableObject, CLLocationManagerDelegate {
//    private let locationManager = CLLocationManager()
//    @Published var userLocation: CLLocationCoordinate2D?
//    @Published var isInSchool = false
//    @Published var distanceToSchool: Double = 0
//    
//    private let schoolCoordinate = CLLocationCoordinate2D(latitude: 11.560701, longitude: 104.877266)
//    private let radius: Double = 7.0
//
//    override init() {
//        super.init()
//        locationManager.delegate = self
//        locationManager.desiredAccuracy = kCLLocationAccuracyBestForNavigation
//        locationManager.requestAlwaysAuthorization()
//        locationManager.startUpdatingLocation()
//    }
//
//    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
//        guard let newLocation = locations.last else { return }
//
//        let school = CLLocation(latitude: schoolCoordinate.latitude, longitude: schoolCoordinate.longitude)
//        let distance = newLocation.distance(from: school)
//        let inside = distance <= radius
//
//        DispatchQueue.main.async {
//            self.userLocation = newLocation.coordinate
//            self.distanceToSchool = distance
//            self.isInSchool = inside
//        }
//    }
//}

import Foundation
import CoreLocation
import SwiftUI

class RealTimeSchoolTracker: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let locationManager = CLLocationManager()
    
    @Published var userLocation: CLLocationCoordinate2D?
    @Published var isInSchool = false
    @Published var distanceToSchool: Double = 0
    
    private let schoolCoordinate = CLLocationCoordinate2D(latitude: 11.575752, longitude: 104.889410)
    
    private let radius: Double = 50
    
    
    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBestForNavigation
        locationManager.distanceFilter = kCLDistanceFilterNone
        locationManager.requestAlwaysAuthorization()
        locationManager.startUpdatingLocation()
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
}
