import SwiftUI

struct StudentNotificationView: View {
    @Environment(\.colorScheme) var colorScheme
    @State private var selectedTab: NotificationTabStudent = .all
    
    var body: some View {
        ZStack{
            Color(colorScheme == .light ? Color.background : Color.clear)
                .ignoresSafeArea(.all)
            VStack{
                // notification navigation
                NotificationTab(selectedTab: $selectedTab)

                // notification container
                ScrollView{
                    switch selectedTab {
                    case .all:
                        AllTab()
                    case .myRequest:
                        MyRequestTab()
                    case .permission:
                        PermissionTab()
                    case .leave:
                        LeaveTab()
                    case .overtime:
                        OvertimeTab()
                    }
                }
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
                Text("Notification")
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
