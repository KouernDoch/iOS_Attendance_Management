import SwiftUI

struct OvertimeSheet: View {
    @EnvironmentObject var languageManager : LanguageManager
    @StateObject var user = ProfileAdminViewModel()
    @StateObject var viewModel = OvertimeViewModel()
    @ObservedObject var standbyInstructorViewModel: StandByInstructorViewModel
    @State var instructor: [StandbyInstructorResponseInstructor]
    @Binding var instructorID : String
    
    @State var count: Int = 0
        
//    let currentUser = AuthViewModel().getUserRole()
    
    var geo: GeometryProxy
//    var standbyInstructorItem: StandbyInstructorItem
    var activity: StandbyInstructorItem
    var currentUser: UserRoles
    var onJoinTap: (String) -> Void
    
    let grayColor: Color = Color(red: 0x9D/255, green: 0xB2/255, blue: 0xCE/255)
        
    var body: some View {
        VStack{
//            Text("Test: \(standbyInstructorViewModel.standbyInstructorItem?.items.first?.dutyDate ?? "")")

            NavigationStack{
                HStack{
                    VStack (alignment: .leading){
                        Text(languageManager.localizedString(forKey: "start_time"))
                            .font(.custom(languageManager.getEngilshFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                        
                        Text(activity.startTime)
                            .font(.custom(languageManager.getEngilshFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                    }
                    .padding(.trailing)
                    
                    VStack (alignment: .leading){
                        Text(languageManager.localizedString(forKey: "end_time"))
                            .font(.custom(languageManager.getEngilshFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                        Text(activity.endTime)
                            .font(.custom(languageManager.getEngilshFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))

                    }
                    
                    Spacer()
                    
                    Text(activity.status)
                        .font(.custom(languageManager.getEngilshFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                        .padding(.vertical, geo.size.width * 0.019)
                        .padding(.horizontal, geo.size.width * 0.08)
                        .foregroundColor(activity.statusColor)
                        .background(activity.statusColor.opacity(0.15))
                        .cornerRadius(geo.size.width * 0.025)
                }
                .padding(.top, 20)
                
                // Attendee card
                ScrollView{
                    LazyVStack(spacing: 16) {
                        if standbyInstructorViewModel.isLoading{
                            OvertimeCardSkeleton()
                        }
                        else if standbyInstructorViewModel.standbyInstructorItem.isEmpty {
                            VStack(spacing: 8) {
                                Text("No data here!!")
                                    .font(.headline)
                                    .foregroundColor(.gray)
                            }
                            .frame(maxWidth: .infinity, minHeight: 200)
                        }
                        else {
                            ForEach(standbyInstructorViewModel.instructorResponse, id: \.overtimeId) { standbyInstructorItem in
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
                    .padding(.bottom, geo.size.width * 0.08)
                }
                .scrollIndicators(.hidden)
                
                Spacer()
                
                if currentUser == .staff {
                    if activity.status == "PENDING" || activity.status == "REJECTED" {
                        Button(action: {
                            onJoinTap(instructorID)
                        }) {
                            Text(languageManager.localizedString(forKey: "complet_overtime"))
                                .font(.custom(languageManager.getEngilshFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity, minHeight: geo.size.width * 0.13)
                                .background(.secon)
                                .cornerRadius(geo.size.width * 0.03)
                        }
                        .disabled(true)
                        .opacity(0.5)
                    } else{
                        Group{
                            let isOwn = instructor.contains(where: { $0.userId == user.user?.userID })
                            if !instructorID.isEmpty {
                                Button(action: {
                                    print("Buttotnn send IDDDDDD : \(instructorID)")
                                    
                                    Task{
                                        await standbyInstructorViewModel.fetchUpdateCompleteOvertime(standByInstructorId: instructorID)
                                        // Dismiss sheet after completion
                                        onJoinTap(instructorID)
                                    }
                                }) {
                                    Text(languageManager.localizedString(forKey: "complet_overtime"))
                                        .font(.custom(languageManager.getEngilshFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity, minHeight: geo.size.width * 0.13)
                                        .background(.secon)
                                        .cornerRadius(geo.size.width * 0.03)
                                }
                                .disabled(!isOwn ? true : false)
                                .opacity(!isOwn ? 0.5 : 1)
                            }
                        }
                    }
                }else if currentUser == .student{
                    if activity.status == "APPROVED" || activity.status == "REJECTED" {
                        Button(action: {
                            onJoinTap(instructorID)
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
                    } else {
                        if activity.id != instructorID.self {
                            Text("You cannot complete extra activity that's not yours.!!")
                        }else{
                            Button(action: {
                                // close sheet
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
                        }
                    }
                }
            }
            .padding(.horizontal)
        }
        .task {
            await user.loadAdminProfile()
        }
        .task(id: instructorID) {
            guard !instructorID.isEmpty else { return }
            await standbyInstructorViewModel.fetchInstuctorByID(instructorID: instructorID)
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
            VStack(spacing: 10) {
                HStack{
                    SkeletonView(shape: RoundedRectangle(cornerRadius: 10))
                        .frame(width: 5 ,height: 120)
                    HStack{
                        VStack (spacing: 10){
                            SkeletonView(shape: RoundedRectangle(cornerRadius: 10))
                                .frame(width: 120, height: 30)

                            SkeletonView(shape: RoundedRectangle(cornerRadius: 10))
                                .frame(width: 120, height: 30)
                        }
                        VStack (spacing: 10){
                            SkeletonView(shape: RoundedRectangle(cornerRadius: 10))
                                .frame(width: 120, height: 30)

                            SkeletonView(shape: RoundedRectangle(cornerRadius: 10))
                                .frame(width: 120, height: 30)
                        }
                        VStack (spacing: 10){
                            Spacer()
                            SkeletonView(shape: RoundedRectangle(cornerRadius: 10))
                                .frame(width: 120, height: 30)
                                .padding(.bottom)
                        }
                    }
                }
            }
            .frame(height: 100)
            .padding(.trailing)
            .background(.whi)
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.08), radius: 4, x: 0, y: 2)
        }
    }
}

#Preview{
    OvertimeCardSkeleton()
}
