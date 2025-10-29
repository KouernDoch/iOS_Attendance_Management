

import SwiftUI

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
    let startTimeTitle: String = "Start from"
    let endTimeTitle: String = "End at"
    let durationTitle: String = "Duration"
    
    var body: some View {
        GeometryReader { geometry in
            HStack(spacing: 0) {
                Rectangle()
                    .fill(Color.random())
                    .frame(width: 5)
                    .cornerRadius(3)
                    .padding(.vertical)
                    .padding(.leading)

                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 12) {
                        // name and start time
                        HStack {
                            VStack(alignment: .leading, spacing: 10){
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(nameTitle)
                                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.029))
                                        .foregroundColor(.black.opacity(0.6))
                                    Text(instructorName)
                                        .font(.custom(languageManager.getFont(),size :geometry.size.width*0.032))
                                        .fontWeight(.semibold)
                                        .foregroundColor(.black)
                                }
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(startTimeTitle)
                                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.029))
                                        .foregroundColor(.black.opacity(0.6))
                                    Text(startTime)
                                        .font(.custom(languageManager.getFont(),size :geometry.size.width*0.032))
                                        .fontWeight(.semibold)
                                        .foregroundColor(.black)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity * 1.2, alignment: .leading)

                        // shift and end time
                        HStack {
                            VStack(alignment: .leading, spacing: 10){
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(shiftTitle)
                                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.029))
                                        .foregroundColor(.black.opacity(0.6))
                                    Text(shift)
                                        .font(.custom(languageManager.getFont(),size :geometry.size.width*0.032))
                                        .fontWeight(.semibold)
                                        .foregroundColor(.black)
                                }
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(endTimeTitle)
                                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.029))
                                        .foregroundColor(.black.opacity(0.6))
                                    Text(endTime )
                                        .font(.custom(languageManager.getFont(),size :geometry.size.width*0.032))
                                        .fontWeight(.semibold)
                                        .foregroundColor(.black)
                                }
                            }
                        }
                        .padding(.horizontal)
                        .frame(width: .infinity, alignment: .leading)
                        
                        // day type and end duration
                        HStack {
                            VStack(alignment: .leading, spacing: 10){
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(DayTypeTitle ?? "Type")
                                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.029))
                                        .foregroundColor(.black.opacity(0.6))
                                    Text(weekdayType)
                                        .font(.custom(languageManager.getFont(),size :geometry.size.width*0.032))
                                        .fontWeight(.semibold)
                                        .foregroundColor(.black)
                                }.opacity(DayTypeTitle == nil ? 0 : 1)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(durationTitle)
                                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.029))
                                        .foregroundColor(.black.opacity(0.6))
                                    Text("\(duration )h")
                                        .font(.custom(languageManager.getFont(),size :geometry.size.width*0.032))
                                        .fontWeight(.semibold)
                                        .foregroundColor(.black)
                                }
                            }
                        }
                        .padding(.horizontal)
                        .frame(width: .infinity , alignment: .leading)

                    }
                    .padding(.bottom, 10)
                }
                .padding(.horizontal)
                .background(Color.white)
            }
            .background(Color.white)
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.08), radius: 4, x: 0, y: 2)
        }
        .frame(height: 120)
    }
}

#Preview {
    StudentHome()
        .environmentObject(LanguageManager.shared)
}
