


import SwiftUI

struct StaffHome: View {
    @EnvironmentObject var languageManager: LanguageManager
    @State private var isVerified = false
    @State private var showSuccessMessage = false
    @State private var currentAction: ActionType = .checkIn
    @State private var swipeOffset: CGFloat = 0
    
    @StateObject var attendanceStaffViewModel = StaffAttendaceViewModel()
    @StateObject var checkinCheckoutViewModel = CheckinCheckoutViewModel()
    @StateObject var attendanceStudentViewModel = AttenanceStudentViewModel()
    
    @State private var checkInTime: String? = nil
    @State private var checkOutTime: String? = nil
    @State var role: UserRoles = .staff
    
    @StateObject private var alertManager = NativeAlertManager.shared
    @State var isClose: Bool = false
    
    // progress color
    let presentColor: Color = Color(red: 123/255, green: 221/255, blue: 123/255)
    let lateColor: Color = Color(red: 0xFF/255, green: 0xA9/255, blue: 0x62/255)
    let absentColor: Color = Color(red: 0xF9/255, green: 0x63/255, blue: 0x63/255)
    
    // background colorr
    let presentBGColor: Color = Color(red: 123/255, green: 221/255, blue: 123/255).opacity(0.2)
    let lateBGColor: Color = Color(red: 0xFF/255, green: 0xA9/255, blue: 0x62/255).opacity(0.2)
    let absentBGColor: Color = Color(red: 0xF9/255, green: 0x63/255, blue: 0x63/255).opacity(0.2)

    @Binding var isUnlocked: Bool
    @State var isUnlock: Bool = false
    @State var showingAlertCustom: Bool = false
    
    @StateObject var staffStatisticViewModel = StaffStatisticViewModel()
    @StateObject var overViewModel : OvertimeRequestViewModel
    @StateObject var standByInstructorViewModel = StandByInstructorViewModel()
        
    var body: some View {
        GeometryReader { geo in
            
            let today = Date()
            let calendar = Calendar.current
            
            let _ = Double(calendar.component(.day, from: today))
            let totalDays = Double(calendar.daysInMonth(for: today))
            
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
                                    TotalAttendanceCard(
                                        staffStatisticViewModel: staffStatisticViewModel,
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
                            //                            StaffMultiGaugeView()
                            //                                .frame(height: geo.size.width * 0.31)
                            HStack (spacing: 20){
                                StaffGaugeChartView(
                                    value: Double(staffStatisticViewModel.staffStatisticModelStaffStats?.present ?? 0),
                                    maxValue: totalDays,
                                    backgroundColor: presentBGColor,
                                    foregroundColor: presentColor,
                                    valueColor: presentColor,
                                    statusLabel: languageManager.localizedString(forKey: "present")
                                )
                                StaffGaugeChartView(
                                    value: Double(staffStatisticViewModel.staffStatisticModelStaffStats?.late ?? 0),
                                    maxValue: totalDays,
                                    backgroundColor: lateBGColor,
                                    foregroundColor: lateColor,
                                    valueColor: lateColor,
                                    statusLabel: languageManager.localizedString(forKey: "late")
                                )
                                
                                StaffGaugeChartView(
                                    value: Double(staffStatisticViewModel.staffStatisticModelStaffStats?.absent ?? 0),
                                    maxValue: totalDays,
                                    backgroundColor: absentBGColor,
                                    foregroundColor: absentColor,
                                    valueColor: absentColor,
                                    statusLabel: languageManager.localizedString(forKey: "absent")
                                )
                            }
                            .frame(height: geo.size.width * 0.25)
                            .padding()
                            .background(Color.whi)
                            
                            .cornerRadius(20)
                            .shadow(color: Color.black.opacity(0.06), radius: 10, x: 0, y: 6)
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                            )
                            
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
                        }
                        .padding(.horizontal)
                        .padding(.bottom)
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
                .onChange(of: isUnlocked) { oldValue, newValue in
                    if newValue == true {
                        isUnlock = true
                        isClose = false
                    }
                }
                .task {
                    await staffStatisticViewModel.fetchStaffStatistic()
                    await standByInstructorViewModel.fetchStandByInstructor()
                }
                
//                if showSuccessMessage {
//                    SuccessView(currentAction: currentAction, onDone: handleDone)
//                }
            }
            .onChange(of: isUnlocked) { oldValue, newValue in
                if newValue == true {
                    isUnlock = true
                    isClose = false
                    // Update action based on attendance status
                    Task {
                        await checkinCheckoutViewModel.getAttendanceToday()
                        if ((checkinCheckoutViewModel.checkinCheckoutResponse?.payload?.checkIn) != nil) {
                            currentAction = .checkOut
                        } else {
                            currentAction = .checkIn
                        }
                        // Reset isUnlocked after a small delay to allow UI to update
                        try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
                        isUnlocked = false
                    }
                }
            }
            .onAppear {
                Task{
                    await checkinCheckoutViewModel.getAttendanceToday()
                    if ((checkinCheckoutViewModel.checkinCheckoutResponse?.payload?.checkIn) != nil) {
                        currentAction = .checkOut
                    } else {
                        currentAction = .checkIn
                    }
                }
            }
            .refreshable{
                await standByInstructorViewModel.fetchStandByInstructor()
                await staffStatisticViewModel.fetchStaffStatistic()
                await checkinCheckoutViewModel.getAttendanceToday()
            }
//            .onChange(of: currentAction){
//                currentAction = currentAction == .checkIn ? .checkOut : .checkOut
//            }
        }
        .overlay(alignment: .bottom){
            if (isUnlock) {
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
    }
            
    private func performAction() {
            withAnimation(.spring()) {
                swipeOffset = 250
//                if showSuccessMessage == false {
                    swipeOffset = 0
                    isClose = true
//                }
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


struct CustomAlertView: View {
    @Binding var isPresented: Bool
    
    var title: String
    @State var message: String = ""
    var onConfirm: (() -> Void)?
    var onCancel: (() -> Void)?

    var body: some View {
        ZStack {
            Color.clear
                .edgesIgnoringSafeArea(.all)
                .onTapGesture {
                    isPresented = false
                }
            VStack(spacing: 20) {
                Text(title)
                    .font(.headline)
                    .padding(.top)
                
                TextEditor(text: $message)
                    .frame(height: 40)
                    .padding(.horizontal)
                HStack {
                    PrimaryButton(title: "Cancel", backgroundColor: Color.prime.opacity(0.3), textColor: Color.prime, shadow: 0){
                        onCancel?()
                        isPresented = false
                    }
                    PrimaryButton(title: "Confirm") {
                        onConfirm?()
                        isPresented = false
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding()
            }
            .frame(width: 280)
            .background(Color.white)
            .cornerRadius(15)
            .shadow(radius: 10)
        }
        .offset(y: -30)
    }
}
