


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



func extraActivityCardView(date: String, instructorName: String, attendee: Int, overtimeType: String, geo: GeometryProxy, colorScheme: ColorScheme) -> some View {
    

    VStack{
        HStack{
            VStack(alignment: .leading){
                Text("Date")
                    .padding(.bottom, 4)
                    .font(.system(size: geo.size.width * 0.042))
                    .opacity(0.5)
                Text(date)
                    .font(.system(size: geo.size.width * 0.043))
                    .fontWeight(.bold)

            }
            
            Spacer()
            
            Text("Overtime")
                .font(.system(size: geo.size.width * 0.042))
                .foregroundColor(Color(red: 0.2588, green: 0.6471, blue: 0.9608))
                .padding(.horizontal, 20)
                .padding(.vertical, 9)
                .background(Color(red: 0.2588, green: 0.6471, blue: 0.9608).opacity(0.12))
                .cornerRadius(10)
        }
        
        Divider()
            .padding(.vertical, 8)
        
        HStack{
            VStack(alignment: .leading){
                Text("instructor_name")
                    .padding(.bottom, 4)
                    .font(.system(size: geo.size.width * 0.04))
                    .opacity(0.5)

                Text(instructorName)
                    .font(.system(size: geo.size.width * 0.043))
                    .fontWeight(.bold)
            }
            
            Spacer()
            
            VStack(alignment: .leading){
                Text("attendee")
                    .padding(.bottom, 4)
                    .font(.system(size: geo.size.width * 0.04))
                    .opacity(0.5)

                Text(String(attendee))
                    .font(.system(size: geo.size.width * 0.043))
                    .fontWeight(.bold)
            }
            
            Spacer()
            
            VStack(alignment: .leading){
                Text("type")
                    .padding(.bottom, 4)
                    .font(.system(size: geo.size.width * 0.04))
                    .opacity(0.5)

                Text(overtimeType)
                    .font(.system(size: geo.size.width * 0.043))
                    .fontWeight(.bold)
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


#Preview {
    StudentHome()
        .environmentObject(LanguageManager.shared)
}

