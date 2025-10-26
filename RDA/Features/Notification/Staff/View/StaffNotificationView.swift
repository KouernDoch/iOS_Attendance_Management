import SwiftUI

struct StaffNotificationView: View {
    @Environment(\.colorScheme) var colorScheme
    @State private var selectedTab: NotificationTabStaff = .all
    
    var body: some View {
        ZStack{
            Color(colorScheme == .light ? Color.background : Color.clear)
                .ignoresSafeArea(.all)
            VStack{
                // notification navigation
                NotificationTab(selectedTab: $selectedTab)

                // notification container
                TabView(selection: $selectedTab) {
                    AllTab()
                        .tag(NotificationTabStaff.all)

                    MyRequestTab()
                        .tag(NotificationTabStaff.myRequest)

                    PermissionTab()
                        .tag(NotificationTabStaff.permission)

                    LeaveTab()
                        .tag(NotificationTabStaff.leave)

                    OvertimeTab()
                        .tag(NotificationTabStaff.overtime)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }
            .padding(.horizontal)
        }
        .navigationBarBackButtonHidden(true)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar{
            ToolbarItem(placement: .navigationBarLeading){
                CustomBackButtonView(icon: "chevron.left")
            }
            ToolbarItem(placement: .principal){
                Text("notification")
                    .bold()
            }
        }
    }
}

#Preview {
//    NotificationView()
    ContentView()
        .environmentObject(LanguageManager.shared)
}
