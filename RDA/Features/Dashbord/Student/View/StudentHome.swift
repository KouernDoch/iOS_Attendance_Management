import SwiftUI

struct StudentHome: View {
    @EnvironmentObject var languageManager: LanguageManager
    
    @StateObject var studentAttendanceViewModel = StudentAttendanceViewModel()
    @StateObject var attendanceStudentViewModel = AttenanceStudentViewModel()
    @StateObject var checkinCheckoutViewModel = CheckinCheckoutViewModel()
    @StateObject private var alertManager = NativeAlertManager.shared
    
    @State private var currentAction: ActionType = .checkIn
    @State private var showSuccessMessage = false
    @State var showingCustomAlert: Bool = false
    @State private var swipeOffset: CGFloat = 0
    @State private var isVerified = false
    @State var role: UserRoles = .student
    @State var isUnlock: Bool = false
    @State var isClose: Bool = false
    @Binding var isUnlocked: Bool
    @StateObject var overViewModel : OvertimeRequestViewModel
    @StateObject var standByInstructorViewModel: StandByInstructorViewModel = StandByInstructorViewModel()
    @StateObject var studentStatisticViewModel = StudentStatisticViewModel()
    
    var body: some View {
        GeometryReader { geo in
            ZStack{
                VStack(alignment: .center){
                    HeaderComponentView(userRoles: $role, geometry: geo)
                    ScrollView{
                        OneLineWeekView(geo: geo)
                            .padding(.vertical)
                        VStack(alignment: .leading, spacing: 16){
                            Text(languageManager.localizedString(forKey: "attendance"))
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                .fontWeight(.semibold)
                            Grid(alignment: .topLeading, horizontalSpacing: 16, verticalSpacing: 16) {
                                GridRow {
                                    CreditAttendanceCard(
                                        studentStatisticViewModel: studentStatisticViewModel,
                                        geo: geo
                                    )
                                    Grid(alignment: .topLeading, horizontalSpacing: 16, verticalSpacing: 16) {
                                        GridRow {
                                            CheckInInfoView(
                                                geo: geo,
                                                checkInTime: checkinCheckoutViewModel.checkinCheckoutResponse?.payload?.checkIn,
                                                checkinOutStatus: checkinCheckoutViewModel.checkinCheckoutResponse?.payload?.checkInStatus
                                            )
                                        }
                                        GridRow {
                                            CheckOutInfoView(
                                                geo: geo,
                                                checkInTime: checkinCheckoutViewModel.checkinCheckoutResponse?.payload?.checkOut,
                                                checkinOutStatus: checkinCheckoutViewModel.checkinCheckoutResponse?.payload?.checkOutStatus
                                            )
                                        }
                                    }
                                }
                            }
                            Text(languageManager.localizedString(forKey: "attendance_summary"))
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                .fontWeight(.semibold)
                            
                            VStack{
                                StuMultiGaugeView(
                                    studentStatisticViewModel: studentStatisticViewModel
                                )
//                                .task {
//                                    await studentStatisticViewModel.fetchStudentStatistic()
//                                }
                            }
                            .frame(height: geo.size.width * 0.31)

                            Text(languageManager.localizedString(forKey: "extra_activity"))
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                .fontWeight(.semibold)
                            
                            VStack{
                                if (standByInstructorViewModel.isLoading || standByInstructorViewModel.standByInstructor == nil) && standByInstructorViewModel.standbyInstructorItem.isEmpty {
                                    SkeletonCardExtraActivity()
                                } else if standByInstructorViewModel.standbyInstructorItem.isEmpty {
                                    if let error = standByInstructorViewModel.errorMessage {
                                        ErrorMessage(message: error)
                                    } else {
                                        EmptyDataView(geo: geo)
                                    }
                                } else {
                                    ExtraActivityCardView(
                                        geo: geo,
                                        id: "",
                                        overViewModel: overViewModel,
                                        standByInstructorViewModel: standByInstructorViewModel
                                    )
                                }
                            }
                            .task {
                                await standByInstructorViewModel.fetchStandByInstructor()
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom)
                        if let error = checkinCheckoutViewModel.errorMessage{
                            ErrorMessage(message: error)
                        }
                    }
                    
                    VStack {
//                        if (isUnlock && !showSuccessMessage) {
//                            if !isClose {
//                                SwipeButtonView(
//                                    currentAction: currentAction,
//                                    swipeOffset: $swipeOffset,
//                                    onComplete: performAction
//                                )
//                            }
//                        }
                    }
                    .animation(.bouncy, value: isUnlock)
                    .onChange(of: isUnlock){ oldValue, newValue in
                        if newValue == true {
                            DispatchQueue.main
                                .asyncAfter(deadline: .now() + 5){
                                    isUnlock = false
                                    isClose = true
                                }
                        }
                    }
                    .background(.clear)
                    
                }
                .scrollIndicators(.hidden)
//                if showSuccessMessage {
//                    SuccessView(currentAction: currentAction, onDone: handleDone)
//                }
            }
            .onChange(of: isUnlocked) { oldValue, newValue in
                if newValue == true {
                    isUnlock = true
                    isClose = false
                }
            }
//            .task {
//                await studentStatisticViewModel.fetchStudentStatistic()
//            }
            .onAppear {
                Task{
                    await studentStatisticViewModel.fetchStudentStatistic()
                    await checkinCheckoutViewModel.getAttendanceToday()
                    if ((checkinCheckoutViewModel.checkinCheckoutResponse?.payload?.checkIn) != nil) {
                        currentAction = .checkOut
                    } else {
                        currentAction = .checkIn
                    }
                }
            }
            .onChange(of: isUnlocked) { oldValue, newValue in
                if newValue == true {
                    if ((checkinCheckoutViewModel.checkinCheckoutResponse?.payload?.checkIn) != nil) {
                        currentAction = .checkOut
                    } else {
                        currentAction = .checkIn
                    }
                    DispatchQueue.main.async {
                        isUnlocked = false
                    }
                }
            }
            .refreshable{
                await standByInstructorViewModel.fetchStandByInstructor()
                await studentStatisticViewModel.fetchStudentStatistic()
                await checkinCheckoutViewModel.getAttendanceToday()
            }
//            if let checkinOutError = checkinCheckoutViewModel.errorMessage{
//                
//            }
        }
        .overlay(alignment: .bottom){
            if (isUnlock && !showSuccessMessage) {
                if !isClose {
                    SwipeButtonView(
                        currentAction: currentAction,
                        swipeOffset: $swipeOffset,
                        onComplete: performAction
                    )
                    .padding(.bottom, 12)
                }
            }
        }
//        .onChange(of: currentAction){
//            currentAction = currentAction == .checkIn ? .checkOut : .checkOut
//        }
    }
    
    private func performAction() {
        withAnimation(.spring()) {
            swipeOffset = 250
            if showSuccessMessage == false {
                swipeOffset = 0
                isClose = true
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            withAnimation {
                if currentAction == .checkIn {
                    Task{
                        await checkinCheckoutViewModel.checkin()
                    }
                    if checkinCheckoutViewModel.isSuccess{
                        showSuccessMessage = true
                        attendanceStudentViewModel.checkInTime = Date()
                    }
                } else {
                    Task{
                        await checkinCheckoutViewModel.checkout()
                    }
                    if checkinCheckoutViewModel.isSuccess{
                        showSuccessMessage = true
                        attendanceStudentViewModel.checkOutTime = Date()
                    }
                }
            }
        }
    }
    private func handleDone() {
        withAnimation {
            showSuccessMessage = false
            isVerified = false
            currentAction = currentAction == .checkIn ? .checkOut : .checkIn
            isUnlock = false
        }
    }
}


#Preview {
    ContentView()
        .environmentObject(LanguageManager.shared)
}
