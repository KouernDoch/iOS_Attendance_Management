

import SwiftUI

struct StaffAbsentView: View {
    @EnvironmentObject var languageManager: LanguageManager

    @State private var absentCount: Int = 3
    
    var geo: GeometryProxy
    var totalStaff: Int = 34

    var body: some View {
        VStack {
            StaffProgressBarView(
                count: $absentCount,
                title: languageManager.localizedString(forKey: "absent"),
                maxCount: totalStaff,
                progressColor: Color(red: 249/255, green: 99/255, blue: 99/255),
                geo: geo
            )
        }
    }
}


#Preview {
    ContentView()
        .environmentObject(LanguageManager.shared)
}
