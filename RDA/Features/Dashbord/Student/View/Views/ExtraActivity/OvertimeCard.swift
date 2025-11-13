

import SwiftUI


//struct OvertimeCard: View {
//    @EnvironmentObject var languageManager : LanguageManager
//    
//    var instructorName: String = "Unknown"
//    var shift: String = "Unknown"
//    var startTime: String = "Unknown"
//    var endTime: String = "Unknown"
//    var weekdayType: String = "Unknown"
//    var duration: String = "Unknown"
//    var status: String = "Unknown"
//    
//    var nameTitle: String = "Name"
//    var shiftTitle: String = "Shift"
//    var DayTypeTitle: String? = "Type"
//    var startTimeTitle: String = "Start from"
//    var endTimeTitle: String = "End at"
//    var durationTitle: String = "Duration"
//    
//    var body: some View {
//        GeometryReader { geometry in
//            HStack(spacing: 0) {
//                Rectangle()
//                    .fill(Color.random())
//                    .frame(width: 5)
//                    .cornerRadius(3)
//                    .padding(.vertical)
//                    .padding(.leading)
//                
//                Text("\(instructorName)")
//                
//                VStack(alignment: .leading, spacing: 12) {
//                    HStack(spacing: 12) {
//                        // name and start time
//                        HStack {
//                            VStack(alignment: .leading, spacing: 10){
//                                VStack(alignment: .leading, spacing: 3) {
//                                    Text("\(languageManager.localizedString(forKey: nameTitle))")
//                                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.032))
//                                        .foregroundColor(.blac.opacity(0.6))
//                                    Text(instructorName)
//                                        .font(.custom(languageManager.getFont(),size :geometry.size.width*0.035))
//                                        .fontWeight(.semibold)
//                                        .foregroundColor(.blac)
//                                }
//                                VStack(alignment: .leading, spacing: 3) {
//                                    Text("\(languageManager.localizedString(forKey: startTimeTitle))")
//                                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.032))
//                                        .foregroundColor(.blac.opacity(0.6))
//                                    Text("\(startTime)")
//                                        .font(.custom(languageManager.getFont(),size :geometry.size.width*0.035))
//                                        .fontWeight(.semibold)
//                                        .foregroundColor(.blac)
//                                }
//                            }
//                        }
//                        .frame(maxWidth: .infinity * 1.2, alignment: .leading)
//                        
//                        // shift and end time
//                        HStack {
//                            VStack(alignment: .leading, spacing: 10){
//                                VStack(alignment: .leading, spacing: 3) {
//                                    Text("\(languageManager.localizedString(forKey: shiftTitle))")
//                                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.032))
//                                        .foregroundColor(.blac.opacity(0.6))
//                                    Text("\(shift)")
//                                        .font(.custom(languageManager.getFont(),size :geometry.size.width*0.035))
//                                        .fontWeight(.semibold)
//                                        .foregroundColor(.blac)
//                                }
//                                VStack(alignment: .leading, spacing: 3) {
//                                    Text("\(languageManager.localizedString(forKey: endTimeTitle))")
//                                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.032))
//                                        .foregroundColor(.blac.opacity(0.6))
//                                    Text("\(endTime)")
//                                        .font(.custom(languageManager.getFont(),size :geometry.size.width*0.035))
//                                        .fontWeight(.semibold)
//                                        .foregroundColor(.blac)
//                                }
//                            }
//                        }
//                        .padding(.horizontal)
//                        
//                    }
//                    .padding(.bottom, 10)
//                }
//                .padding(.horizontal)
//                .background(Color.whi)
//            }
//            .background(.whi)
//            .cornerRadius(12)
//            .shadow(color: Color.black.opacity(0.08), radius: 4, x: 0, y: 2)
//        }
////        .frame(height: 120)
//    }
//}



struct OvertimeCard: View {
    @EnvironmentObject var languageManager : LanguageManager
    
    let instructorName: String
    let shift: String
    let startTime: String
    let endTime: String
    let weekdayType: String
    let duration: String
    let status: String
    
    var nameTitle: String = "Name"
    var shiftTitle: String = "Shift"
    var DayTypeTitle: String? = "Type"
    var startTimeTitle: String = "Start from"
    var endTimeTitle: String = "End at"
    var durationTitle: String = "Duration"
    
    var body: some View {
        GeometryReader { geometry in
            HStack(spacing: 0) {
                Rectangle()
                    .fill(Color.random())
                    .frame(width: 5, height: geometry.size.width * 0.23)
                    .cornerRadius(3)
                    .padding(.vertical)
                    .padding(.leading)

                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 12) {
                        // name and start time
                        HStack {
                            VStack(alignment: .leading, spacing: 10){
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("\(languageManager.localizedString(forKey: nameTitle))")
                                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.032))
                                        .foregroundColor(.blac.opacity(0.6))
                                    Text(instructorName)
                                        .font(.custom(languageManager.getFont(),size :geometry.size.width*0.035))
                                        .fontWeight(.semibold)
                                        .foregroundColor(.blac)
                                }
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("\(languageManager.localizedString(forKey: startTimeTitle))")
                                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.032))
                                        .foregroundColor(.blac.opacity(0.6))
                                    Text("\(startTime)")
                                        .font(.custom(languageManager.getFont(),size :geometry.size.width*0.035))
                                        .fontWeight(.semibold)
                                        .foregroundColor(.blac)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity * 1.2, alignment: .leading)

                        // shift and end time
                        HStack {
                            VStack(alignment: .leading, spacing: 10){
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("\(languageManager.localizedString(forKey: shiftTitle))")
                                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.032))
                                        .foregroundColor(.blac.opacity(0.6))
                                    Text("\(shift)")
                                        .font(.custom(languageManager.getFont(),size :geometry.size.width*0.035))
                                        .fontWeight(.semibold)
                                        .foregroundColor(.blac)
                                }
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("\(languageManager.localizedString(forKey: endTimeTitle))")
                                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.032))
                                        .foregroundColor(.blac.opacity(0.6))
                                    Text("\(endTime)")
                                        .font(.custom(languageManager.getFont(),size :geometry.size.width*0.035))
                                        .fontWeight(.semibold)
                                        .foregroundColor(.blac)
                                }
                            }
                        }
                        .padding(.horizontal)
                        HStack {
                            VStack(alignment: .leading, spacing: 10){
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(languageManager.localizedString(forKey: DayTypeTitle ?? "Type"))
                                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.032))
                                        .foregroundColor(.blac.opacity(0.6))
                                    Text(weekdayType)
                                        .font(.custom(languageManager.getFont(),size :geometry.size.width*0.035))
                                        .fontWeight(.semibold)
                                        .foregroundColor(.blac)
                                }.opacity(DayTypeTitle == nil ? 0 : 1)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(languageManager.localizedString(forKey: durationTitle))
                                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.032))
                                        .foregroundColor(.blac.opacity(0.6))
                                    Text("\(duration )h")
                                        .font(.custom(languageManager.getFont(),size :geometry.size.width*0.035))
                                        .fontWeight(.semibold)
                                        .foregroundColor(.blac)
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.bottom, 10)
                }
                .padding(.horizontal)
                .background(Color.whi)
            }
            .background(.whi)
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.08), radius: 4, x: 0, y: 2)
            .frame(height: geometry.size.width * 0.4)
        }
//        .frame(height: 120)
    }
}
