import SwiftUI

struct StaffAttendanceView: View {
    
    @EnvironmentObject var languageManager: LanguageManager
    
    @StateObject var adminStatisticViewModel = AdminStatisticViewModel()
    
//    @State private var staffCount: Int = 23

//    var maxStaff: Int = 23 
    var progressColor: Color = Color(red: 123/255, green: 221/255, blue: 123/255)
    
    var geo: GeometryProxy
    
        
    var body: some View {
        
        ZStack{
            
            let present = Int(adminStatisticViewModel.adminStatisticModelPayload?.adminStats.staffPresent ?? 0)

            Circle()
                .trim(from: 0.0, to: 0.5)
                .stroke(.gray.opacity(0.15),
                        style: StrokeStyle(lineWidth: geo.size.width * 0.04, lineCap: .round))
                .rotationEffect(.degrees(180))
            Circle()
                .trim(from: 0.0, to: 0.5)
                .stroke(progressColor,
                        style: StrokeStyle(lineWidth: geo.size.width * 0.04, lineCap: .round))
                .rotationEffect(.degrees(180))
                .animation(.easeInOut(duration: 0.6), value: present)
            
            Text("\(present)")
                .font(.system(size: geo.size.width * 0.08, weight: .bold, design: .rounded))
                .padding(.bottom, geo.size.width * 0.05)
            
            Text(languageManager.localizedString(forKey: "present"))
                .font(.custom(languageManager.getFont(), size: geo.size.width * 0.05))
                .padding(.top, geo.size.width * 0.21)
        }
        .padding(.horizontal, geo.size.width * 0.06)
        .foregroundColor(progressColor)
//        .offset(y: geo.size.width * 0.02)
        .frame(maxWidth: .infinity)
        .frame(height: geo.size.width * 0.46)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.whi)
                .shadow(color: Color.black.opacity(0.06), radius: 10, x: 0, y: 6)
        )
        .task {
            await adminStatisticViewModel.fetchAdminStatistic()
        }
    }
}

#Preview {
//    ContentView()
//        .environmentObject(LanguageManager.shared)
    
    GeometryReader {geo in
        StaffAttendanceView(geo: geo)
            .environmentObject(LanguageManager.shared)
    }
}
