import SwiftUI

struct ExtraActivityCardView: View {
    @EnvironmentObject var languageManager : LanguageManager

    var geo: GeometryProxy
    
    @Environment(\.colorScheme) var colorScheme
    
    @State private var isSelectedActivity: StandbyInstructorItem?
    @State private var navigateToOvertimeRequest = false
    @State private var showButton = false
    @StateObject var viewModel = ExtraActivityCardViewModel()
    @State var id: String
    
    @StateObject var standByInstructorViewModel: StandByInstructorViewModel = StandByInstructorViewModel()
    @StateObject var overViewModel : OvertimeRequestViewModel
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 15){
                ForEach(standByInstructorViewModel.standbyInstructorItem?.items ?? [], id: \.standbyInstructorId) { activity in
                    extraActivityCardView(
                        date: activity.dutyDate,
                        instructorName: activity.instructor.fullName ?? "Unknown",
                        attendee: activity.totalStudentOvertimes,
                        overtimeType: activity.isWeekday,
                        geo: geo,
                        colorScheme: colorScheme
                    )
                    .onTapGesture {
                        standByInstructorViewModel.instructorID = activity.standbyInstructorId
                        id = activity.standbyInstructorId
                        isSelectedActivity = activity
                        showButton = true
                    }
                }
                .sheet(item: $isSelectedActivity, onDismiss: {
                    if navigateToOvertimeRequest {
                        navigateToOvertimeRequest = true
                    }else{
                        showButton = false
                    }
                }) { activity in
                    NavigationStack{
                        OvertimeSheet(
                            instructorID: $id,
                            geo: geo,
                            activity: activity,
                            onJoinTap: {
                                navigateToOvertimeRequest = true
                                isSelectedActivity = nil
                            }
                        )
                        .presentationDetents([.fraction(0.85)])
                        .presentationDragIndicator(.visible)
                    }
                }
                
//                if showButton {
//                    Button {
//                        navigateToOvertimeRequest = true
//                    } label: {
//                        Text(languageManager.localizedString(forKey: "join_overtime"))
//                            .font(.custom(languageManager.getEngilshFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
//                            .foregroundColor(.white)
//                            .frame(maxWidth: .infinity, minHeight: geo.size.width * 0.13)
//                            .background(.secon)
//                            .cornerRadius(geo.size.width * 0.03)
//                    }
//                }
            }
            .navigationDestination(isPresented: $navigateToOvertimeRequest) {
                OvertimeRequestView(overViewModel: overViewModel).navigationBarBackButtonHidden(true)
            }
            .task {
                await standByInstructorViewModel.fetchStandByInstructor()
            }
        }
    }
}
struct extraActivityCardView: View {
    @EnvironmentObject var languageManager: LanguageManager
    
    var date: String
    var instructorName: String
    var attendee: Int
//    var overtimeType: String
    var overtimeType: Bool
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
                    Text(toDate(languageManager.localizedString(forKey: date)))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                        .fontWeight(.bold)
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
//                    Text(languageManager.localizedString(forKey: String(overtimeType)))
                    Text(String(overtimeType ? "Weekday" : "Weekend"))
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
    ContentView()
        .environmentObject(LanguageManager.shared)
}
