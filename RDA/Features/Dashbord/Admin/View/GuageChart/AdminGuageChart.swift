import SwiftUI
struct AdminGaugeChartView: View {
    let value: Double
    let maxValue: Double
    let backgroundColor: Color
    let foregroundColor: Color
    let showValue: Bool
    let valueColor: Color
    let statusLabel: String
    @State private var animatedValue: Double = 0
    
    init(
        value: Double,
        maxValue: Double = 100,
        backgroundColor: Color = Color.gray.opacity(0.3),
        foregroundColor: Color = Color.gray,
        showValue: Bool = true,
        valueColor: Color = Color(red: 0x46/255, green: 0xB4/255, blue: 0x79/255),
        statusLabel: String = "Count"
    ) {
        self.value = value
        self.maxValue = maxValue
        self.backgroundColor = backgroundColor
        self.foregroundColor = foregroundColor
        self.showValue = showValue
        self.valueColor = valueColor
        self.statusLabel = statusLabel
    }

    var body: some View {
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            let lineWidth = size * 0.12
            let valueFontSize = size * 0.25
            let labelFontSize = size * 0.13
            
            ZStack {
                Circle()
                    .stroke(backgroundColor, lineWidth: lineWidth)
                Circle()
                    .trim(from: 0, to: animatedValue / maxValue)
                    .stroke(
                        foregroundColor,
                        style: StrokeStyle(
                            lineWidth: lineWidth,
                            lineCap: .round
                        )
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 1.0), value: animatedValue)
                if showValue {
                    VStack(spacing: 4) {
                        Text("\(Int(animatedValue))")
                            .font(.custom(LanguageManager.shared.getFont(), size: valueFontSize))
                            .bold()
                            .foregroundColor(valueColor)
                            .minimumScaleFactor(0.5)
                        Text(LanguageManager.shared.localizedString(forKey: statusLabel))
                            .font(.custom(LanguageManager.shared.getFont(), size: labelFontSize))
                            .foregroundColor(valueColor.opacity(0.7))
                            .minimumScaleFactor(0.5)
                    }
                }
            }
            .onAppear {
                withAnimation(.easeInOut(duration: 1.0)) {
                    animatedValue = value
                }
            }
        }
    }
}


struct AdminMultiGaugeView: View {
    @EnvironmentObject var languageManager: LanguageManager

    let totalStudents: Double = 100
    let lateCount: Double = 12
    let absentCount: Double = 5
    
    //color
    let presentColor: Color = Color(red: 123/255, green: 221/255, blue: 123/255)
    let lateColor: Color = Color(red: 0xFF/255, green: 0xA9/255, blue: 0x62/255)
    let absentColor: Color = Color(red: 0xF9/255, green: 0x63/255, blue: 0x63/255)
    
    //backgrond colorr
    let presentBGColor: Color = Color(red: 123/255, green: 221/255, blue: 123/255).opacity(0.2)
    let lateBGColor: Color = Color(red: 0xFF/255, green: 0xA9/255, blue: 0x62/255).opacity(0.2)
    let absentBGColor: Color = Color(red: 0xF9/255, green: 0x63/255, blue: 0x63/255).opacity(0.2)
        
    var geo: GeometryProxy
    
    var body: some View {
        
        let presentCount: Double = totalStudents - (lateCount + absentCount)

//        GeometryReader { geo in
            VStack(alignment: .center){
                Group {
                    HStack(alignment: .center, spacing: 16) {
                        AdminGaugeChartView(
                            value: presentCount,
                            maxValue: totalStudents,
                            backgroundColor: presentBGColor,
                            foregroundColor: presentColor,
                            valueColor: presentColor,
                            statusLabel: languageManager.localizedString(forKey: "present")
                        )
                        
                        AdminGaugeChartView(
                            value: lateCount,
                            maxValue: totalStudents,
                            backgroundColor: lateBGColor,
                            foregroundColor: lateColor,
                            valueColor: lateColor,
                            statusLabel: languageManager.localizedString(forKey: "late")
                        )
                        
                        AdminGaugeChartView(
                            value: absentCount,
                            maxValue: totalStudents,
                            backgroundColor: absentBGColor,
                            foregroundColor: absentColor,
                            valueColor: absentColor,
                            statusLabel: languageManager.localizedString(forKey: "absent")
                        )

                    }
                }
                .offset(x: geo.size.width * 0.012)
                .frame(height: geo.size.width * 0.23)
                .padding()
                .background(Color.whi)
                
                .cornerRadius(20)
                .shadow(color: Color.black.opacity(0.06), radius: 10, x: 0, y: 6)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                )
            }
        }
//    }
}

//#Preview {
//    ContentView()
//        .environmentObject(LanguageManager.shared)
//}
