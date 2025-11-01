import Foundation
import SwiftUI
struct checkInOutInfoCard: View {
    var icon: String, title: String
    var time: Date?
    var geo: GeometryProxy
    var colorScheme: ColorScheme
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
            Text(time != nil ? formatDateTime(time!) : "-- : --")
                .font(.custom(LanguageManager.shared.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                .fontWeight(.medium)
            Text(LanguageManager.shared.localizedString(forKey: "on_time"))
                .font(.custom(LanguageManager.shared.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                .fontWeight(.light)
        }
    }
}
#Preview {
    StudentHome()
        .environmentObject(LanguageManager.shared)
}
