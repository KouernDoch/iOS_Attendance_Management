import Foundation
import SwiftUI
struct checkInOutInfoCard: View {
    var icon: String, title: String
    var time: String?
    var checkinOutStatus: String?
    var geo: GeometryProxy
    var colorScheme: ColorScheme
    
    func validateStatus(statusCode: String?) -> String {
        guard let status = statusCode else { return "Unknown" }
        
        if status == "ON_TIME" {
            return "On time"
        }else if status == "EARLY_LEAVE" {
            return "Early leave"
        }else if status == "MISS_SCAN"{
            return "Miss scan"
        }else if status == "PERMISSION"{
            return "Permission"
        }else{
            return "Late"
        }
    }
    
    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Image(icon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: geo.size.width * 0.06)
                    .padding(.vertical, geo.size.width * 0.02)
                    .padding(.horizontal, geo.size.width * 0.032)
                    .background(Color(red: 0.92, green: 0.94, blue: 0.996))
                    .cornerRadius(7)
                Text(LanguageManager.shared.localizedString(forKey: title))
                    .font(.custom(LanguageManager.shared.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
            }
            Text((time != nil ? time : "-- : --") ?? "No time")
                .font(.custom(LanguageManager.shared.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                .fontWeight(.medium)
            Text(
                (checkinOutStatus != nil ? validateStatus(statusCode: checkinOutStatus) : "")
            )
            .font(.custom(LanguageManager.shared.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
            .fontWeight(.light)
        }
    }
}
