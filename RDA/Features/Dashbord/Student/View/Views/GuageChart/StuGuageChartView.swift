

import SwiftUI

struct StuGaugeChartView: View {
    @EnvironmentObject var languageManager : LanguageManager

    var value: Double
    var maxValue: Double
    let backgroundColor: Color
    let foregroundColor: Color
    var showValue: Bool
    let valueColor: Color
    var statusLabel: String
    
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
                    .trim(from: 0, to: value / maxValue)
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
                        Text("\(Int(value))")
                            .font(.system(size: valueFontSize, weight: .bold))
                            .foregroundColor(valueColor)
                            .minimumScaleFactor(0.5)
                            .animation(.easeInOut(duration: 1.0), value: animatedValue)

                        Text(languageManager.localizedString(forKey: statusLabel))
                            .font(.system(size: labelFontSize))
                            .foregroundColor(valueColor.opacity(0.7))
                            .minimumScaleFactor(0.5)
                    }
                }
            }
            .onChange(of: value ) { oldValue, newValue in
                withAnimation(.easeInOut(duration: 1.0)) {
                    animatedValue = value
                }
            }
        }
    }
}


struct StuMultiGaugeView: View {
    @EnvironmentObject var languageManager : LanguageManager
//    @StateObject var studentStatisticViewModel = StudentStatisticViewModel()
//    var studentStatisticViewModel: StudentStatisticViewModel
    @ObservedObject var studentStatisticViewModel: StudentStatisticViewModel
    
    var attendanceStatisticsViewModel: AttendanceStatisticsViewModel = AttendanceStatisticsViewModel()
    
    // progress color
    let presentColor: Color = Color(red: 123/255, green: 221/255, blue: 123/255)
    let lateColor: Color = Color(red: 0xFF/255, green: 0xA9/255, blue: 0x62/255)
    let absentColor: Color = Color(red: 0xF9/255, green: 0x63/255, blue: 0x63/255)
    
    // background colorr
    let presentBGColor: Color = Color(red: 123/255, green: 221/255, blue: 123/255).opacity(0.2)
    let lateBGColor: Color = Color(red: 0xFF/255, green: 0xA9/255, blue: 0x62/255).opacity(0.2)
    let absentBGColor: Color = Color(red: 0xF9/255, green: 0x63/255, blue: 0x63/255).opacity(0.2)

    var body: some View {
        GeometryReader { geo in
            
            let today = Date()
            let calendar = Calendar.current

            let _ = Double(calendar.component(.day, from: today))
            let totalDays = Double(calendar.daysInMonth(for: today))
            
//            let lateCount: Double = 1
//            let absentCount: Double = 0
//            let presentCount = max(0, currentDay - (late + absent))

            let late = Double(studentStatisticViewModel.studentStatistic?.payload.studentStats.late ?? 0)
            let absent = Double(studentStatisticViewModel.studentStatistic?.payload.studentStats.absent ?? 0)
            let present = Double(studentStatisticViewModel.studentStatistic?.payload.studentStats.present ?? 0)
            
            VStack(alignment: .center){
                Group {
                    HStack(spacing: 16) {
                        if studentStatisticViewModel.isLoding {
                            ProgressView(languageManager.localizedString(forKey: "Loading..."))
                        }else{
//                            if let errorMessage = studentStatisticViewModel.errorMessage{
//                                Text("Status Debug: \(errorMessage)")
//                            }
                            
//                            if let status = studentStatisticViewModel.studentStatistic?.status{
//                                Text("Status Debug: \(status)")
//                            }
                            
                            StuGaugeChartView(
                                value: present,
                                maxValue: totalDays,
                                backgroundColor: presentBGColor,
                                foregroundColor: presentColor,
                                valueColor: presentColor,
                                statusLabel: languageManager.localizedString(forKey: "present")
                            )
                            
                            StuGaugeChartView(
                                value: late,
                                maxValue: totalDays,
                                backgroundColor: lateBGColor,
                                foregroundColor: lateColor,
                                valueColor: lateColor,
                                statusLabel: languageManager.localizedString(forKey: "late")
                            )
                            
                            StuGaugeChartView(
                                value: absent,
                                maxValue: totalDays,
                                backgroundColor: absentBGColor,
                                foregroundColor: absentColor,
                                valueColor: absentColor,
                                statusLabel: languageManager.localizedString(forKey: "absent")
                            )
                        }
                    }
                }
                .offset(x: geo.size.width * 0.014)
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
            .task {
                await studentStatisticViewModel.fetchStudentStatistic()
            }
        }
    }
}
