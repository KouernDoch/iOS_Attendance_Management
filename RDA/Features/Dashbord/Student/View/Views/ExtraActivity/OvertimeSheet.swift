import SwiftUI

struct OvertimeSheet: View {
    @EnvironmentObject var languageManager : LanguageManager
    
    @StateObject var viewModel = OvertimeViewModel()
    @StateObject var standbyInstructorViewModel = StandByInstructorViewModel()
    @Binding var instructorID : String
    
    @State var count: Int = 0
    
    var geo: GeometryProxy
//    var standbyInstructorItem: StandbyInstructorItem
    var onJoinTap: () -> Void
    
    let grayColor: Color = Color(red: 0x9D/255, green: 0xB2/255, blue: 0xCE/255)
    
    var body: some View {
        NavigationStack{
//            RoundedRectangle(cornerRadius: geo.size.width * 0.3)
//                .fill(grayColor)
//                .frame(width: geo.size.width * 0.1, height: geo.size.width * 0.015)
//                .padding(.vertical)
//            VStack{
                HStack{
                    VStack (alignment: .leading){
                        Text(languageManager.localizedString(forKey: "date"))
                            .font(.custom(languageManager.getEngilshFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                        
                        //                    Text(standbyInstructorViewModel.standbyInstructorItem?.items.first?.dutyDate ?? "")
                        Text("11-11-2025")
                            .font(.custom(languageManager.getEngilshFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                    }
                    .task {
                        await standbyInstructorViewModel.fetchInstuctorByID(instructorID: instructorID)
                    }
                    
                    Spacer()
                    
                    Text(languageManager.localizedString(forKey: "pending"))
                        .font(.custom(languageManager.getEngilshFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                        .padding(.vertical, geo.size.width * 0.019)
                        .padding(.horizontal, geo.size.width * 0.08)
                        .foregroundColor(.warning)
                        .background(.warning.opacity(0.15))
                        .cornerRadius(geo.size.width * 0.025)
                }
                .padding(.top, 20)
                
                // Attendee card
                //            LazyVStack(spacing: 12) {
                ScrollView{
                    LazyVStack(spacing: 16) {
                        if standbyInstructorViewModel.isLoading{
                            OvertimeCardSkeleton()
                        }else{
                            ForEach(standbyInstructorViewModel.instructorResponse, id: \.overtimeId) { standbyInstructorItem in
                                //                            Text("\(standbyInstructorItem.startedTime ?? "")")
                                OvertimeCard(
                                    instructorName:  standbyInstructorItem.currentUser?.fullName ?? "Unknown",
                                    shift: "PVH",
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
                
                Spacer()
                
                Button(action: {
                    onJoinTap()
                }) {
                    Text(languageManager.localizedString(forKey: "join_overtime"))
                        .font(.custom(languageManager.getEngilshFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, minHeight: geo.size.width * 0.13)
                        .background(.secon)
                        .cornerRadius(geo.size.width * 0.03)
                }
//            }
        }
        .padding(.horizontal)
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
