import SwiftUI

struct StaffAttendanceView: View {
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
            let sizeResponsive = min(geo.size.width * 0.35, geo.size.width * 0.35)
            
            Circle()
                .trim(from: 0.0, to: 0.5)
//                .stroke(Color.gray.opacity(0.15),
//                        style: StrokeStyle(lineWidth: ringWidth, lineCap: .round))
                .stroke(.gray.opacity(0.15),
                        style: StrokeStyle(lineWidth: geo.size.width * 0.04, lineCap: .round))
                .rotationEffect(.degrees(180))
                .offset(y: 12)
                .frame(width: sizeResponsive, height: sizeResponsive)
            
            Circle()
                .trim(from: 0.0, to: progress * 0.5)
                .stroke(progressColor,
                        style: StrokeStyle(lineWidth: geo.size.width * 0.04, lineCap: .round))
                .rotationEffect(.degrees(180))
                .offset(y: 12)
                .frame(width: sizeResponsive, height: sizeResponsive)
                .animation(.easeInOut(duration: 0.6), value: staffCount)
            
            Text("\(staffCount)")
                .font(.system(size: sizeResponsive * 0.2, weight: .bold, design: .rounded))
                .padding(.bottom, geo.size.width * 0.05)
            
            Text("Present")
                .font(.system(size: geo.size.width * 0.05))
                .padding(.top, geo.size.width * 0.21)

        }
        .foregroundColor(progressColor)
//        .foregroundColor(Color(red: 123/255, green: 221/255, blue: 123/255))
        .offset(y: geo.size.width * 0.015)
        .padding(.horizontal, geo.size.width * 0.06)
        .padding(.vertical, geo.size.width * 0.02)
        .frame(maxWidth: .infinity, minHeight: 0, maxHeight: max(geo.size.width * 0.455, 0))
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.06), radius: 10, x: 0, y: 6)
        )
    }
}

#Preview {
    ContentView()
        .environmentObject(LanguageManager.shared)
}
