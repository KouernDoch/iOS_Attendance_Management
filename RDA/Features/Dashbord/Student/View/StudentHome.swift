
import SwiftUI

struct StudentHome: View {
    @State private var isVerified = false
    @State private var showSuccessMessage = false
    @State private var currentAction: ActionType = .checkIn
    @State private var swipeOffset: CGFloat = 0

    @State private var checkInTime: Date? = nil
    @State private var checkOutTime: Date? = nil
    @State var role: UserRoles = .student
        
    var body: some View {
        GeometryReader { geo in
            ZStack{
                VStack{
                    HeaderComponentView(userRoles: $role, geometry: geo)
                    ScrollView{
                        VStack(alignment: .leading){
                            OneLineWeekView(geo: geo)
                            
                            Text("attendance")
                                .font(.system(size: geo.size.width * 0.04))
                                .padding(.vertical, geo.size.width * 0.03)
                            Grid(alignment: .topLeading, horizontalSpacing: 16, verticalSpacing: 16) {
                                GridRow {
                                    CreditAttendanceCard(geo: geo)
                                    Grid(alignment: .topLeading, horizontalSpacing: 16, verticalSpacing: 16) {
                                        GridRow {
                                            CheckInInfoView(
                                                geo: geo,
                                                checkInTime: checkInTime
                                            )
                                        }
                                        GridRow {
                                            CheckOutInfoView(
                                                geo: geo,
                                                checkOutTime: checkOutTime
                                            )
                                        }
                                    }
                                }
                            }
                            
                            
                            Text("attendance_summary")
                                .font(.system(size: geo.size.width * 0.04))
                                .padding(.vertical, geo.size.width * 0.03)
                            StuMultiGaugeView()
                                .frame(height: geo.size.width * 0.31)
                            
                            Text("extra_activity")
                                .font(.system(size: geo.size.width * 0.04))
                                .padding(.vertical, geo.size.width * 0.03)
                            ExtraActivityCardView(geo: geo)
                            
                        }
                        .padding(.horizontal)
                        
                    }
                    
                    
                    VStack{
                        
                        if !isVerified {
                            VerifyButton {
                                withAnimation {
                                    isVerified = true
                                    showSuccessMessage = false
                                    swipeOffset = 0
                                }
                            }
                        }
                        
                        if isVerified && !showSuccessMessage {
                            SwipeButtonView(
                                currentAction: currentAction,
                                swipeOffset: $swipeOffset,
                                onComplete: performAction
                            )
                        }
                        
                    }
                    .background(.clear)
                                        
                }
                .scrollIndicators(.hidden)
                
                if showSuccessMessage {
                    SuccessView(currentAction: currentAction, onDone: handleDone)
                }

            }
        }
    }
        
        // MARK: - Handle Swipe
        private func performAction() {
            withAnimation(.spring()) {
                swipeOffset = 250
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                withAnimation {
                    if currentAction == .checkIn {
                        checkInTime = Date()
                    } else {
                        checkOutTime = Date()
                    }
                    showSuccessMessage = true
                }
            }
        }
        
        private func handleDone() {
            withAnimation {
                showSuccessMessage = false
                isVerified = false
                currentAction = currentAction == .checkIn ? .checkOut : .checkIn
            }
    }
}


#Preview {
    ContentView()
        .environmentObject(LanguageManager.shared)
}
