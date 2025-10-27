import SwiftUI

struct AdminNotificationView: View {
    @Environment(\.colorScheme) var colorScheme
    @State private var selectedTab: NotificationTabAdmin = .all
    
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
                        .tag(NotificationTabAdmin.all)
                    PermissionTab()
                        .tag(NotificationTabAdmin.permission)

                    LeaveTab()
                        .tag(NotificationTabAdmin.leave)

                    OvertimeTab()
                        .tag(NotificationTabAdmin.overtime)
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
