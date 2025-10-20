

import SwiftUI

struct StaffAbsentView: View {
    @State private var lateCount: Int = 8
    @State private var absentCount: Int = 3
    
    var geo: GeometryProxy
//    private let maxCount: Int = 23
    
    var body: some View {
        VStack {
            StaffProgressBarView(
                count: $absentCount,
                title: "Absent",
                maxCount: 5,
                progressColor: Color(red: 249/255, green: 99/255, blue: 99/255), geo: geo // red
            )
        }
    }
}


#Preview {
    ContentView()
}
