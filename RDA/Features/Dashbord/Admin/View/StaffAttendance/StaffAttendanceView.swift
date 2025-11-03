import SwiftUI

struct StaffAttendanceView: View {
    
    @EnvironmentObject var languageManager: LanguageManager

    @State private var staffCount: Int = 23
//    var ringWidth: CGFloat = 17
    var maxStaff: Int = 23
    var progressColor: Color = Color(red: 123/255, green: 221/255, blue: 123/255)
    
    var geo: GeometryProxy
    
    private var progress: Double {
        max(0.0, min(1.0, Double(staffCount) / Double(maxStaff)))
    }
    
    var body: some View {
        ZStack {
            
            Circle()
                .trim(from: 0.0, to: 0.5)
                .stroke(.gray.opacity(0.15),
                        style: StrokeStyle(lineWidth: geo.size.width * 0.04, lineCap: .round))
                .rotationEffect(.degrees(180))
            
            Circle()
                .trim(from: 0.0, to: progress * 0.5)
                .stroke(progressColor,
                        style: StrokeStyle(lineWidth: geo.size.width * 0.04, lineCap: .round))
                .rotationEffect(.degrees(180))
                .animation(.easeInOut(duration: 0.6), value: staffCount)
            
            Text("\(staffCount)")
                .font(.system(size: geo.size.width * 0.08, weight: .bold, design: .rounded))
                .padding(.bottom, geo.size.width * 0.05)
            
            Text(languageManager.localizedString(forKey: "present"))
                .font(.custom(languageManager.getFont(), size: geo.size.width * 0.05))
                .padding(.top, geo.size.width * 0.21)

        }
        .padding(.horizontal)
        .foregroundColor(progressColor)
        .frame(maxWidth: .infinity, maxHeight: geo.size.width * 0.49)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.whi)
                .shadow(color: Color.black.opacity(0.06), radius: 10, x: 0, y: 6)
        )
    }
}

#Preview {
    ContentView()
        .environmentObject(LanguageManager.shared)
}
