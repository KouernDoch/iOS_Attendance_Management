


import SwiftUI

struct StaffHome: View {
    @State private var isVerified = false
    @State private var showSuccessMessage = false
    @State private var currentAction: ActionType = .checkIn
    @State private var swipeOffset: CGFloat = 0

    @State private var checkInTime: Date? = nil
    @State private var checkOutTime: Date? = nil
    @State var role: UserRoles = .student
    
    var body: some View {
        GeometryReader { geo in
            VStack{
                HeaderComponentView(userRoles: $role, geometry: geo)
                ScrollView{
                    VStack(alignment: .leading){
                        OneLineWeekView(geo: geo)
                            .padding(.top)
                        Text("attendance")
                            .font(.system(size: geo.size.width * 0.04))
                            .padding(.vertical, geo.size.width * 0.03)
                        Grid(alignment: .topLeading, horizontalSpacing: 16, verticalSpacing: 16) {
                            GridRow {
                                TotalAttendanceCard(geo: geo)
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
                        StaffMultiGaugeView()
                            .frame(height: geo.size.width * 0.31)
                        
                        Text("extra_activity")
                            .font(.system(size: geo.size.width * 0.04))
                            .padding(.vertical, geo.size.width * 0.03)
                        ExtraActivityCardView(geo: geo)
                        
                        
                    }
                    .padding(.horizontal)
                    
                }
                
                
                VStack {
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
                .frame(width: geo.size.width, alignment: .center)
                .offset(y: geo.size.height * 0.86)
                
                VStack{
                    if showSuccessMessage {
                        SuccessView(currentAction: currentAction, onDone: handleDone)
                    }
                }
                .frame(alignment: .center)
                .offset(x: geo.size.width * 0.14, y: geo.size.height * 0.3)
                
                
            }
            .scrollIndicators(.hidden)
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
//    StaffHome()
//        .environmentObject(LanguageManager.shared)
    ContentView()
        .environmentObject(LanguageManager.shared)
}
