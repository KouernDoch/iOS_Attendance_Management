import SwiftUI
struct AdminGaugeChartView: View {
    var value: Int
    var maxValue: Int
    let backgroundColor: Color
    let foregroundColor: Color
    let showValue: Bool
    let valueColor: Color
    let statusLabel: String
    @State private var animatedValue: Double = 0
    
    init(
        value: Int,
        maxValue: Int = 100,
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
                    .trim(from: 0, to: animatedValue / Double(maxValue))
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
                        Text("\(Int(value))")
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
            .onChange(of: value){ newValue in
                withAnimation(.easeInOut(duration: 1.0)) {
                    animatedValue = Double(newValue)
                }
            }
        }
    }
}


struct AdminMultiGaugeView: View {
    @EnvironmentObject var languageManager: LanguageManager
    
    @ObservedObject var adminStatisticViewModel: AdminStatisticViewModel

//    let totalStudents: Double = 100
//    let lateCount: Double = 12
//    let absentCount: Double = 5
    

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
        
            VStack(alignment: .center){
              
                Group {
                    HStack(alignment: .center, spacing: 16) {
                        AdminGaugeChartView(
//                            value: adminStatisticViewModel.adminStatisticModelPayload?.adminStats.studentPresent ?? 0,
//                            maxValue: adminStatisticViewModel.adminStatisticModelAdminStats?.totalStudent ?? 0,
                            
                            value: adminStatisticViewModel.adminStatisticModelAdminStats?.studentPresent ?? 0,
                            maxValue: adminStatisticViewModel.adminStatisticModelAdminStats?.totalStudent ?? 0,
                            backgroundColor: presentBGColor,
                            foregroundColor: presentColor,
                            valueColor: presentColor,
                            statusLabel: languageManager.localizedString(forKey: "present")
                        )
                        
                        AdminGaugeChartView(
                            value: adminStatisticViewModel.adminStatistic?.payload.adminStats.studentLate ?? 0,
                            maxValue: adminStatisticViewModel.adminStatisticModelAdminStats?.totalStudent ?? 0,
                            backgroundColor: lateBGColor,
                            foregroundColor: lateColor,
                            valueColor: lateColor,
                            statusLabel: languageManager.localizedString(forKey: "late")
                        )

                        AdminGaugeChartView(
                            value: adminStatisticViewModel.adminStatisticModelAdminStats?.studentAbsent ?? 0,
                            maxValue: adminStatisticViewModel.adminStatisticModelAdminStats?.totalStudent ?? 0,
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
                        .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                )
            }
            .task {
                await adminStatisticViewModel.fetchAdminStatistic()
            }
        }
//    }
}

#Preview {
    ContentView()
        .environmentObject(LanguageManager.shared)
}
//Text(" Present \(adminStatisticViewModel.adminStatisticModelPayload?.adminStats.studentPresent)")
