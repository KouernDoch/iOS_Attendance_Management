import SwiftUI

struct ScheduleCard: View {
    @EnvironmentObject var languageManager : LanguageManager
    
    @Environment(\.colorScheme) var colorScheme
    
    let instructorName: String
    let shift: Shift
    let startTime: String
    let endTime: String
    let weekdayType: DayType
    let duration: String
    let status: ScheduleStatus
    
    let nameTitle: String = "Name"
    let shiftTitle: String = "Shift"
    let DayTypeTitle: String? = "Type"
    let startTimeTitle: String = "Start from"
    let endTimeTitle: String = "End at"
    let durationTitle: String = "Duration"
    
    
    func statusColor(status: ScheduleStatus) -> Color {
        if status.rawValue == "Padding" {
            return .warning
        }else if (status.rawValue == "Completed"){
            return .success
        }else{
            return .black
        }
    }
    
    var body: some View {
        GeometryReader { geometry in
            HStack(spacing: 0) {
                Rectangle()
                    .fill(statusColor(status: status ))
                    .frame(width: 5)
                    .cornerRadius(3)
                    .padding()

                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 12) {
                        // name and start time
                        HStack {
                            VStack(alignment: .leading, spacing: 10){
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(nameTitle)
                                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.038))
                                        .foregroundColor(.blac)
                                    Text(instructorName)
                                        .font(.custom(languageManager.getFont(),size :geometry.size.width*0.038))
                                        .fontWeight(.semibold)
                                        .foregroundColor(.blac)
                                }
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(startTimeTitle)
                                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.038))
                                        .foregroundColor(.blac)
                                    Text(startTime)
                                        .font(.custom(languageManager.getFont(),size :geometry.size.width*0.038))
                                        .fontWeight(.semibold)
                                        .foregroundColor(.blac)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        // shift and end time
                        HStack {
                            VStack(alignment: .leading, spacing: 10){
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(shiftTitle)
                                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.038))
                                        .foregroundColor(.blac)
                                    Text(shift.rawValue)
                                        .font(.custom(languageManager.getFont(),size :geometry.size.width*0.038))
                                        .fontWeight(.semibold)
                                        .foregroundColor(.blac)
                                }
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(endTimeTitle)
                                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.038))
                                        .foregroundColor(.blac)
                                    Text(endTime)
                                        .font(.custom(languageManager.getFont(),size :geometry.size.width*0.038))
                                        .fontWeight(.semibold)
                                        .foregroundColor(.blac)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        
                        // day type and end duration
                        HStack {
                            VStack(alignment: .leading, spacing: 10){
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(DayTypeTitle ?? "Type")
                                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.038))
                                        .foregroundColor(.blac)
                                    Text(weekdayType.rawValue)
                                        .font(.custom(languageManager.getFont(),size :geometry.size.width*0.038))
                                        .fontWeight(.semibold)
                                        .foregroundColor(.blac)
                                }.opacity(DayTypeTitle == nil ? 0 : 1)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(durationTitle)
                                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.038))
                                        .foregroundColor(.blac)
                                    Text("\(duration)-hours")
                                        .font(.custom(languageManager.getFont(),size :geometry.size.width*0.038))
                                        .fontWeight(.semibold)
                                        .foregroundColor(.blac)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.bottom, 10)
                }
                .padding(.horizontal)
            }
            .background(colorScheme == .dark ? Color.gra : Color.whi)
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
        }
        .frame(height: 120)
    }
}
#Preview{
    ScheduleView()
        .environmentObject(LanguageManager.shared)
}
