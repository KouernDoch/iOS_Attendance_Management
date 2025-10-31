


import SwiftUI

struct ExtraActivityCardView: View {
    
    var geo: GeometryProxy
    @Environment(\.colorScheme) var colorScheme
    
    @State var isSelectedActivity: ExtraActivity?
        
    let activities: [ExtraActivity] = [
        ExtraActivity(date: "Oct 23, 2025", instructorName: "Cher Doch", attendee: 9, overtimeType: "Weekend"),
        ExtraActivity(date: "Oct 23, 2025", instructorName: "Cher Doch", attendee: 9, overtimeType: "Weekend"),
        ExtraActivity(date: "Oct 22, 2025", instructorName: "Cher Seyha", attendee: 9, overtimeType: "Weekend")
    ]
    
    var body: some View {
        
        VStack(spacing: 15){
            ForEach(activities) { activity in
                extraActivityCardView(date: activity.date, instructorName: activity.instructorName, attendee: activity.attendee, overtimeType: activity.overtimeType, geo: geo, colorScheme: colorScheme)
                    .onTapGesture {
                        isSelectedActivity = activity
                    }
            }
            .sheet(item: $isSelectedActivity, content: {activity in
                VStack(spacing: 12) {
                    OvertimeSheet(geo : geo)
                        .presentationDetents([.fraction(0.85)])
                }
            })
        }
    }
}



struct extraActivityCardView: View {
    @EnvironmentObject var languageManager: LanguageManager
    
    var date: String
    var instructorName: String
    var attendee: Int
    var overtimeType: String
    var geo: GeometryProxy
    var colorScheme: ColorScheme
    var body: some View {
        VStack{
            HStack{
                VStack(alignment: .leading){
                    Text(languageManager.localizedString(forKey:"date"))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .callout).pointSize))
                        .padding(.bottom, 4)
                        .font(.system(size: geo.size.width * 0.042))
                        .opacity(0.5)
                    Text(languageManager.localizedString(forKey: date))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption1).pointSize))
                }
                Spacer()
                Text(languageManager.localizedString(forKey: "overtime"))
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                    .foregroundColor(Color(red: 0.2588, green: 0.6471, blue: 0.9608))
                    .padding(.horizontal, 20)
                    .padding(.vertical, 9)
                    .background(Color(red: 0.2588, green: 0.6471, blue: 0.9608).opacity(0.12))
                    .cornerRadius(10)
            }
            
            Divider()
                .padding(.vertical, 8)
            
            HStack(spacing: 0){
                VStack(alignment: .leading){
                    Text(languageManager.localizedString(forKey: "instructor_name"))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                        .padding(.bottom, 4)
                        .opacity(0.5)
                    Text(instructorName)
                        .font(.custom(languageManager.getEngilshFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                        .fontWeight(.semibold)
                }
                Spacer()
                VStack(alignment: .leading){
                    Text(LanguageManager.shared.localizedString(forKey: "attendee"))
                        .font(.custom(languageManager.getEngilshFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                        .padding(.bottom, 4)
                        .opacity(0.5)
                    Text(String(attendee))
                        .font(.custom(languageManager.getEngilshFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                        .fontWeight(.semibold)
                }
                Spacer()
                VStack(alignment: .leading){
                    Text(LanguageManager.shared.localizedString(forKey: "type"))
                        .font(.custom(languageManager.getEngilshFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                        .padding(.bottom, 4)
                        .opacity(0.5)
                    Text(languageManager.localizedString(forKey: overtimeType))
                        .font(.custom(languageManager.getEngilshFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                        .fontWeight(.semibold)
                }
            }
        }
        .padding(20)
        .background(.whi)
        .cornerRadius(22)
        .overlay {
            RoundedRectangle(cornerRadius: 22)
                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
        }
    }
}


#Preview {
    StudentHome()
        .environmentObject(LanguageManager.shared)
}

