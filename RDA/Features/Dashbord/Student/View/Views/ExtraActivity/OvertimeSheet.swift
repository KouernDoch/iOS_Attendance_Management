import SwiftUI

struct OvertimeSheet: View {
    @EnvironmentObject var languageManager : LanguageManager
    
    @StateObject var viewModel = OvertimeViewModel()
    @StateObject var standbyInstructorViewModel = StandByInstructorViewModel()
    @Binding var instructorID : String
    
    @State var count: Int = 0
        
//    let currentUser: UserRoles = .student
    let currentUser = AuthViewModel().getUserRole()
    
    var geo: GeometryProxy
//    var standbyInstructorItem: StandbyInstructorItem
    var activity: StandbyInstructorItem
    var onJoinTap: (String) -> Void
    
    let grayColor: Color = Color(red: 0x9D/255, green: 0xB2/255, blue: 0xCE/255)
    
    var body: some View {
        VStack{
//            Text("Test: \(standbyInstructorViewModel.standbyInstructorItem?.items.first?.dutyDate ?? "")")

            NavigationStack{
//                        TextFieldBase(value: $instructorID, label: "ddd")
                
                if let error = standbyInstructorViewModel.errorMessage{
                    ErrorMessage(message: error)
                }
                HStack{
                    VStack (alignment: .leading){
                        Text(languageManager.localizedString(forKey: "date"))
                            .font(.custom(languageManager.getEngilshFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                        
                        Text(activity.dutyDate)
                            .font(.custom(languageManager.getEngilshFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                    }
                    
                    Spacer()
                    
                    Text(activity.status)
                        .font(.custom(languageManager.getEngilshFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                        .padding(.vertical, geo.size.width * 0.019)
                        .padding(.horizontal, geo.size.width * 0.08)
                        .foregroundColor(.warning)
                        .background(.warning.opacity(0.15))
                        .cornerRadius(geo.size.width * 0.025)
                }
                .padding(.top, 20)
                .task {
                    await standbyInstructorViewModel.fetchInstuctorByID(instructorID: instructorID)
                }
                
                // Attendee card
                ScrollView{
                    LazyVStack(spacing: 16) {
                        if standbyInstructorViewModel.isLoading{
                            OvertimeCardSkeleton()
                        }else{
                            ForEach(standbyInstructorViewModel.instructorResponse, id: \.overtimeId) { standbyInstructorItem in
//                                Text("Test2222 : \(standbyInstructorItem.currentUser?.fullName ?? "")")
                                OvertimeCard(
                                    instructorName:  standbyInstructorItem.currentUser?.fullName ?? "Unknown",
                                    shift: standbyInstructorItem.currentUser?.className ?? "",
                                    startTime: standbyInstructorItem.startedTime ?? "_",
                                    endTime: standbyInstructorItem.endedTime ?? "_",
                                    weekdayType: "",
                                    duration: standbyInstructorItem.duration ?? "_",
                                    status: standbyInstructorItem.status ?? "Unknown",
                                    nameTitle: languageManager.localizedString(forKey: "student_name"),
                                    shiftTitle: languageManager.localizedString(forKey: "class"),
                                    DayTypeTitle: "",
                                    durationTitle: languageManager.localizedString(forKey: "duration")
                                )
                            }
                            .frame(height: 110)
                        }
                    }
                    .task {
                        await standbyInstructorViewModel.fetchInstuctorByID(instructorID: instructorID)
//                        count = standbyInstructorViewModel.instructorResponse.count
                    }
                    
                }
                .scrollIndicators(.hidden)
                
                Spacer()
                if currentUser == .student {
                    Button(action: {
                        onJoinTap(instructorID)
                        print("Testtttt id: \(instructorID)")
                    }) {
                        Text(languageManager.localizedString(forKey: "join_overtime"))
                            .font(.custom(languageManager.getEngilshFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity, minHeight: geo.size.width * 0.13)
                            .background(.secon)
                            .cornerRadius(geo.size.width * 0.03)
                    }
                }else {
                    Button(action: {
                        onJoinTap(instructorID)
                        print("Testtttt id: \(instructorID)")
                    }) {
                        Text(languageManager.localizedString(forKey: "join_overtime"))
                            .font(.custom(languageManager.getEngilshFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity, minHeight: geo.size.width * 0.13)
                            .background(.secon)
                            .cornerRadius(geo.size.width * 0.03)
                    }
                    .disabled(true)
                    .opacity(0.5)
                }
                
            }
            .padding(.horizontal)
        }
        .task {
            await standbyInstructorViewModel.fetchStandByInstructor()
        }
    }
}

#Preview {
    OvertimeCardSkeleton()
//        .environmentObject(LanguageManager.shared)
//    ContentView()
//        .environmentObject(LanguageManager.shared)
}

struct OvertimeCardSkeleton: View {
    var body: some View {
        ForEach(0..<4, id: \.self) { _ in
            VStack(spacing: 16) {
                HStack{
                    SkeletonView(shape: RoundedRectangle(cornerRadius: 12))
                        .frame(width: 5 ,height: 120)
                    HStack{
                        VStack (spacing: 16){
                            SkeletonView(shape: RoundedRectangle(cornerRadius: 12))
                                .frame(width: 120, height: 50)

                            SkeletonView(shape: RoundedRectangle(cornerRadius: 12))
                                .frame(width: 120, height: 50)
                        }
                        VStack (spacing: 16){
                            SkeletonView(shape: RoundedRectangle(cornerRadius: 12))
                                .frame(width: 120, height: 50)

                            SkeletonView(shape: RoundedRectangle(cornerRadius: 12))
                                .frame(width: 120, height: 50)
                        }
                        VStack (spacing: 16){
                            SkeletonView(shape: RoundedRectangle(cornerRadius: 12))
                                .frame(width: 120, height: 50)

                            SkeletonView(shape: RoundedRectangle(cornerRadius: 12))
                                .frame(width: 120, height: 50)
                        }
                    }
                }
            }
            .frame(height: 120)
        }
    }
}


//struct OvertimeSheet: View {
//    @EnvironmentObject var languageManager : LanguageManager
//    
//    @StateObject var viewModel = OvertimeViewModel()
//    @StateObject var standbyInstructorViewModel = StandByInstructorViewModel()
//    @Binding var instructorID : String
//    
//    @State var count: Int = 0
//    
//    var geo: GeometryProxy
//    var activity: StandbyInstructorItem
//    var onJoinTap: () -> Void  // Closure for joining THIS activity
//    
//    let grayColor: Color = Color(red: 0x9D/255, green: 0xB2/255, blue: 0xCE/255)
//    
//    var body: some View {
//        VStack{
//            NavigationStack{
//                if let error = standbyInstructorViewModel.errorMessage{
//                    ErrorMessage(message: error)
//                }
//                
//                HStack{
//                    VStack (alignment: .leading){
//                        Text(languageManager.localizedString(forKey: "date"))
//                            .font(.custom(languageManager.getEngilshFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
//                        
//                        Text(activity.dutyDate)
//                            .font(.custom(languageManager.getEngilshFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
//                    }
//                    
//                    Spacer()
//                    
//                    Text(activity.status)
//                        .font(.custom(languageManager.getEngilshFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
//                        .padding(.vertical, geo.size.width * 0.019)
//                        .padding(.horizontal, geo.size.width * 0.08)
//                        .foregroundColor(.warning)
//                        .background(.warning.opacity(0.15))
//                        .cornerRadius(geo.size.width * 0.025)
//                }
//                .padding(.top, 20)
//                .task {
//                    await standbyInstructorViewModel.fetchInstuctorByID(instructorID: instructorID)
//                }
//                
//                // Attendee card - Shows students who already joined this overtime
//                ScrollView{
//                    LazyVStack(spacing: 16) {
//                        if standbyInstructorViewModel.isLoading{
//                            OvertimeCardSkeleton()
//                        } else {
//                            ForEach(standbyInstructorViewModel.instructorResponse, id: \.overtimeId) { standbyInstructorItem in
//                                OvertimeCard(
//                                    instructorName: standbyInstructorItem.currentUser?.fullName ?? "Unknown",
//                                    shift: standbyInstructorItem.currentUser?.className ?? "",
//                                    startTime: standbyInstructorItem.startedTime ?? "_",
//                                    endTime: standbyInstructorItem.endedTime ?? "_",
//                                    weekdayType: "",
//                                    duration: standbyInstructorItem.duration ?? "_",
//                                    status: standbyInstructorItem.status ?? "Unknown",
//                                    nameTitle: languageManager.localizedString(forKey: "student_name"),
//                                    shiftTitle: languageManager.localizedString(forKey: "class"),
//                                    DayTypeTitle: "",
//                                    durationTitle: languageManager.localizedString(forKey: "duration")
//                                )
//                            }
//                            .frame(height: 110)
//                        }
//                    }
//                    .task {
//                        await standbyInstructorViewModel.fetchInstuctorByID(instructorID: instructorID)
//                    }
//                }
//                
//                Spacer()
//                
//                // Single button to join THIS activity/standby instructor session
//                Button(action: {
//                    onJoinTap()  // Join this specific activity
//                }) {
//                    Text(languageManager.localizedString(forKey: "join_overtime"))
//                        .font(.custom(languageManager.getEngilshFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
//                        .foregroundColor(.white)
//                        .frame(maxWidth: .infinity, minHeight: geo.size.width * 0.13)
//                        .background(.secon)
//                        .cornerRadius(geo.size.width * 0.03)
//                }
//            }
//            .padding(.horizontal)
//        }
//        .task {
//            await standbyInstructorViewModel.fetchStandByInstructor()
//        }
//    }
//}
