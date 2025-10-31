import SwiftUI
struct RealTimeSchoolView: View {
    @StateObject private var tracker = RealTimeSchoolTracker()
    
    var body: some View {
        VStack(spacing: 16) {
            if let location = tracker.userLocation {
                Text("Lat: \(location.latitude)")
                Text("Lon: \(location.longitude)")
            }
            
            Text("Distance: \(String(format: "%.2f", tracker.distanceToSchool)) m")
                .font(.headline)
            
            Text(tracker.isInSchool ? "IN SCHOOL" : "OUTSIDE SCHOOL")
                .font(.largeTitle)
                .foregroundColor(tracker.isInSchool ? .green : .red)
        }
        .padding()
    }
}
