



import SwiftUI

struct StaffGaugeChartView: View {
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
        maxValue: Double,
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

#Preview {
    StaffHome()
        .environmentObject(LanguageManager.shared)
}
