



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
            let lineWidth = size * 0.12 // ✅ responsive line width
            let valueFontSize = size * 0.25 // ✅ responsive font size
            let labelFontSize = size * 0.13
            
            ZStack {
                // Background circle
                Circle()
                    .stroke(backgroundColor, lineWidth: lineWidth)

                // Progress circle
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

                // Value text
                if showValue {
                    VStack(spacing: 4) {
                        Text("\(Int(animatedValue))")
                            .font(.system(size: valueFontSize, weight: .bold))
                            .foregroundColor(valueColor)
                            .minimumScaleFactor(0.5)

                        Text(statusLabel)
                            .font(.system(size: labelFontSize))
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
    let gauges: [(value: Double, color: Color, statusLabel: String)] = [
        (90, Color(red: 123/255, green: 221/255, blue: 123/255), "Present"), // Green
        (12, Color(red: 0xFF/255, green: 0xA9/255, blue: 0x62/255), "Late"),    // Orange
        (5, Color(red: 0xF9/255, green: 0x63/255, blue: 0x63/255), "Absent")    // Red
    ]
    
    let gaugesBackgroundColor: [(value: Double, color: Color)] = [
        (60, Color(red: 123/255, green: 221/255, blue: 123/255).opacity(0.2)), // Green
        (80, Color(red: 0xFF/255, green: 0xA9/255, blue: 0x62/255).opacity(0.2)), // Orange
        (40, Color(red: 0xF9/255, green: 0x63/255, blue: 0x63/255).opacity(0.2))  // Red
    ]
        
    var body: some View {
        GeometryReader { geo in
            VStack(alignment: .center){
                Group {
                    HStack(spacing: 16) {
                        ForEach(0..<gauges.count, id: \.self) { item in
                            
                            AdminGaugeChartView(
                                value: gauges[item].value,
                                backgroundColor: gaugesBackgroundColor[item].color,
                                foregroundColor: gauges[item].color,
                                valueColor: gauges[item].color,
                                statusLabel: gauges[item].statusLabel
                            )
                        }
                    }
                }
                .frame(height: geo.size.width * 0.25)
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
    }
}

#Preview {
    AdminMultiGaugeView()
}
