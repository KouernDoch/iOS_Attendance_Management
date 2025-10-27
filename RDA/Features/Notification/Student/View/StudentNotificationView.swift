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
                TabView(selection: $selectedTab) {
                    AllTab()
                        .tag(NotificationTabStudent.all)

                    MyRequestTab()
                        .tag(NotificationTabStudent.myRequest)

                    PermissionTab()
                        .tag(NotificationTabStudent.permission)

                    LeaveTab()
                        .tag(NotificationTabStudent.leave)

                    OvertimeTab()
                        .tag(NotificationTabStudent.overtime)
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
