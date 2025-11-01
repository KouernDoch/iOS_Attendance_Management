

import SwiftUI

struct OvertimeSheet: View {
    
    @StateObject var viewModel = OvertimeViewModel()
    
    var geo: GeometryProxy
    
    let grayColor: Color = Color(red: 0x9D/255, green: 0xB2/255, blue: 0xCE/255)
        
    
    var body: some View {
        VStack{
            RoundedRectangle(cornerRadius: geo.size.width * 0.3)
                .fill(grayColor)
                .frame(width: geo.size.width * 0.1, height: geo.size.width * 0.015)
                .padding(.vertical)
            
            HStack{
                VStack (alignment: .leading){
                    Text("date")
                        .font(.subheadline)
                    Text("Apr 23, 2026")
                        .font(.headline)
                }
                
                Spacer()
                
                Text("Panding")
                    .font(.subheadline)
                    .padding(.vertical, geo.size.width * 0.019)
                    .padding(.horizontal, geo.size.width * 0.08)
                    .foregroundColor(.warning)
                    .background(.warning.opacity(0.15))
                    .cornerRadius(geo.size.width * 0.025)
            }
            
            // Attendee card
            LazyVStack(spacing: 12) {
                ScrollView{
                    ForEach(viewModel.overtimeList) { schedule in
                        OvertimeCard(instructorName: schedule.studentName, shift: schedule.studetClass, startTime: schedule.startTime, endTime: schedule.endTime, weekdayType: "", duration: schedule.duration, status: "String",nameTitle: "Student Name",shiftTitle: "Class",DayTypeTitle: "")
                        
                    }
                    
                }
                Button(action: {
                    
                }, label: {
                    Text("join_overtime")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, minHeight: geo.size.width * 0.13)
                        .background(.secon)
                        .cornerRadius(geo.size.width * 0.03)
                })
            }
        }
        .padding(.horizontal)
    }
}



#Preview {
    StudentHome()
        .environmentObject(LanguageManager.shared)
}
