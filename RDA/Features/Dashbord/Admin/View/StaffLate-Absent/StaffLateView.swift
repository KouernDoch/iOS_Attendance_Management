


import SwiftUI

struct StaffProgressBarView: View {
    @EnvironmentObject var languageManager: LanguageManager

    @Binding var count: Int
    @Environment(\.colorScheme) var colorScheme

    var title: String
    var maxCount: Int
    var progressColor: Color
//    var barHeight: CGFloat = 8
    
    var geo: GeometryProxy
    
//    let barWidth: CGFloat = 130
    
    private var progress: Double {
        max(0.0, min(1.0, Double(count) / Double(maxCount)))
    }
    
    var body: some View {
        VStack(spacing: 20) {
            
            HStack {
                Text(languageManager.localizedString(forKey: title))
                    .font(.system(size: geo.size.width * 0.042))
                    .opacity(progress > 0 ? 1 : 0)
                    .animation(.easeInOut(duration: 0.6), value: count)
                
                Spacer()
                
                Text("\(count)")
                    .font(.system(size: geo.size.width * 0.049))
                    .foregroundColor(Color(red: 0.639, green: 0.659, blue: 0.667))
                    .scaleEffect(progress > 0 ? 1 : 0.5)
                    .opacity(progress > 0 ? 1 : 0)
                    .animation(.spring(response: 0.5, dampingFraction: 0.7), value: count)
            }
            
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.gray.opacity(0.15))
                    .frame(width: geo.size.width * 0.34, height: geo.size.width * 0.02)
                
                Capsule()
                    .fill(progressColor)
                    .frame(width: geo.size.width * 0.34 * progress, height: geo.size.width * 0.02)
                    .animation(.easeInOut(duration: 0.8), value: count)
            }
        }
        .padding()
//        .frame(width: geo.size.width * 0.44, height: geo.size.width * 0.2)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.whi)
                .shadow(color: Color.black.opacity(0.06), radius: 10, x: 0, y: 6)
        )
    }
}

struct StaffLateView: View {
    @EnvironmentObject var languageManager: LanguageManager

    @State private var lateCount: Int = 8
    @State private var absentCount: Int = 3
//    private let maxCount: Int = 23
    
    var geo: GeometryProxy
    
    var body: some View {
        VStack {
            StaffProgressBarView(
                count: $lateCount,
                title: languageManager.localizedString(forKey: "late"),
                maxCount: 15,
                progressColor: Color(red: 1.0, green: 0.66, blue: 0.38), geo: geo // orange
            )
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(LanguageManager.shared)
}
