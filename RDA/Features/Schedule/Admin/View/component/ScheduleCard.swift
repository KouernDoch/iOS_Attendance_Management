import SwiftUI

struct ScheduleCard: View {
    @EnvironmentObject var languageManager : LanguageManager
    
    @Environment(\.colorScheme) var colorScheme
    
    let instructorName: String?
    let shift: Shift?
    let startTime: String?
    let endTime: String?
    let weekdayType: DayType?
    let duration: String?
    let status: ScheduleStatus?
        
    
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
                    .fill(statusColor(status: status ?? .Padding ))
                    .frame(width: 5)
                    .cornerRadius(3)
                    .padding()

                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 12) {
                        HStack {
                            VStack(alignment: .leading, spacing: 10){
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(languageManager.localizedString(forKey: "name"))
                                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.038))
                                        .foregroundColor(.blac)
                                    Text(instructorName ?? "Unkown")
                                        .font(.custom(languageManager.getFont(),size :geometry.size.width*0.038))
                                        .fontWeight(.semibold)
                                        .foregroundColor(.blac)
                                }
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(languageManager.localizedString(forKey: "start_from"))
                                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.038))
                                        .foregroundColor(.blac)
                                    Text(startTime ?? "Unkown")
                                        .font(.custom(languageManager.getFont(),size :geometry.size.width*0.038))
                                        .fontWeight(.semibold)
                                        .foregroundColor(.blac)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        HStack {
                            VStack(alignment: .leading, spacing: 10){
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(languageManager.localizedString(forKey: "shift"))
                                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.038))
                                        .foregroundColor(.blac)
                                    Text(shift?.rawValue ?? "Unkown")
                                        .font(.custom(languageManager.getFont(),size :geometry.size.width*0.038))
                                        .fontWeight(.semibold)
                                        .foregroundColor(.blac)
                                }
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(languageManager.localizedString(forKey: "end_at"))
                                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.038))
                                        .foregroundColor(.blac)
                                    Text(endTime ?? "Unkown")
                                        .font(.custom(languageManager.getFont(),size :geometry.size.width*0.038))
                                        .fontWeight(.semibold)
                                        .foregroundColor(.blac)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        
                        HStack {
                            VStack(alignment: .leading, spacing: 10){
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(languageManager.localizedString(forKey: "type"))
                                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.038))
                                        .foregroundColor(.blac)
                                    Text(weekdayType?.rawValue ?? "Unkown")
                                        .font(.custom(languageManager.getFont(),size :geometry.size.width*0.038))
                                        .fontWeight(.semibold)
                                        .foregroundColor(.blac)
                                }
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(languageManager.localizedString(forKey: "duration"))
                                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.038))
                                        .foregroundColor(.blac)
                                    Text(duration == "--" ? "--" : "\(duration ?? "Unkown")-hours")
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
