


import SwiftUI

struct StaffProgressBarView: View {
    @EnvironmentObject var languageManager: LanguageManager
//    @Binding var count: Int
    @Environment(\.colorScheme) var colorScheme

    var title: String
    var maxCount: Int
    var progressColor: Color
    var count: Int
    
    var geo: GeometryProxy
        
    private var progress: CGFloat {
        guard maxCount > 0 else {
            return 0
        }
        return min(1, CGFloat(count) / CGFloat(maxCount))
    }
        
    var body: some View {
        VStack(spacing: 20) {
            HStack {
                Text(languageManager.localizedString(forKey: title))
                    .font(.system(size: geo.size.width * 0.042))
                    .animation(.easeInOut(duration: 0.6), value: count)
                
                Spacer()
                
                Text("\(count)")
                    .font(.system(size: geo.size.width * 0.047))
                    .foregroundColor(Color(red: 0.639, green: 0.659, blue: 0.667))
                //                        .scaleEffect(progress > 0 ? 1 : 0.5)
                    .animation(.spring(response: 0.5, dampingFraction: 0.7), value: count)
            }
            
            ZStack(alignment: .leading) {
                GeometryReader{ geoInside in
                    
                    Capsule()
                        .fill(Color.gray.opacity(0.15))
                        .frame(height: geoInside.size.width * 0.05)
                    
                    Capsule()
                        .fill(progressColor)
                        .frame(
                            width: progress * geoInside.size.width,
                            height: geoInside.size.width * 0.05
                        )
                        .animation(.easeInOut(duration: 0.8), value: progress)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.whi)
                .shadow(color: Color.black.opacity(0.06), radius: 10, x: 0, y: 6)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
        )
    }
}

#Preview {
    ContentView()
        .environmentObject(LanguageManager.shared)
}
