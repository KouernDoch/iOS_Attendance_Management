import SwiftUI

struct StudentHome: View {
    @EnvironmentObject var languageManager: LanguageManager
    
    @StateObject var attendanceStudentViewModel = AttenanceStudentViewModel()
    @StateObject var studentAttendanceViewModel = StudentAttendanceViewModel()
    
    @StateObject var checkinCheckoutViewModel = CheckinCheckoutViewModel()
    
    @State private var isVerified = false
    @State private var showSuccessMessage = false
    @AppStorage("check_student") private var currentAction: ActionType = .checkIn
    @State private var swipeOffset: CGFloat = 0
    @State var role: UserRoles = .student
    
    @Binding var isUnlocked: Bool
    @State var isUnlock: Bool = false
    
    @State var showingCustomAlert: Bool = false
    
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
                                    CreditAttendanceCard(geo: geo)
                                    Grid(alignment: .topLeading, horizontalSpacing: 16, verticalSpacing: 16) {
                                        GridRow {
                                            CheckInInfoView(
                                                geo: geo,
                                                checkInTime: attendanceStudentViewModel.checkInTime
                                            )
                                        }
                                        GridRow {
                                            CheckOutInfoView(
                                                geo: geo,
                                                checkOutTime:  attendanceStudentViewModel.checkOutTime
                                            )
                                        }
                                    }
                                }
                            }
                            Text(languageManager.localizedString(forKey: "attendance_summary"))
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                .fontWeight(.semibold)
                            StuMultiGaugeView()
                                .frame(height: geo.size.width * 0.31)
                            //                            AttendanceStatisticsView()
                            Text(languageManager.localizedString(forKey: "extra_activity"))
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                .fontWeight(.semibold)
                            ExtraActivityCardView(geo: geo, id: "")
                            
                        }
                        .padding(.horizontal)
                        .padding(.bottom)
                    }
                    VStack{
                        if (isUnlock && !showSuccessMessage) {
                            SwipeButtonView(
                                currentAction: currentAction,
                                swipeOffset: $swipeOffset,
                                onComplete: performAction
                            )
                        }
                    }
                    .background(.clear)
                    if let error = checkinCheckoutViewModel.errorMessage {
                        Text("Error: \(error)")
                    }
                }
                .scrollIndicators(.hidden)
                if showSuccessMessage {
                    SuccessView(currentAction: currentAction, onDone: handleDone)
                }
            }
            .onChange(of: isUnlocked) { oldValue, newValue in
                if newValue == true {
                    isUnlock = true
                }
            }
        }
        .onChange(of: checkinCheckoutViewModel.isSuccess){
            if checkinCheckoutViewModel.isSuccess {
                showSuccessMessage = true
            }else{
                showSuccessMessage = false
            }
        }
    }
    private func performAction() {
        withAnimation(.spring()) {
            swipeOffset = 250
            if showSuccessMessage == false {
                swipeOffset = 0
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            withAnimation {
                if currentAction == .checkIn {
                    Task{
                        await checkinCheckoutViewModel.checkin()
                    }
                    attendanceStudentViewModel.checkInTime = Date()
                } else {
                    Task{
                        await checkinCheckoutViewModel.checkout()
                    }
                    attendanceStudentViewModel.checkOutTime = Date()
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
