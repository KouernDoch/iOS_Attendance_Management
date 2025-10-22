import SwiftUI

struct NotificationView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var languageManager: LanguageManager
    
    @State private var selectedTab: NotificationTab = .all
    
    var body: some View {
        ZStack{
            Color(colorScheme == .light ? Color.background : Color.clear)
                .ignoresSafeArea(.all)
            VStack{
                // notification navigation
                ScrollView(.horizontal, showsIndicators: false){
                    HStack(spacing: 16){
                        ForEach(NotificationTab.allCases, id: \.self){ tab in
                            Button{
                                selectedTab = tab
                            }label: {
                                VStack(spacing: 4){
                                    Text(tab.rawValue)
                                        .font(.custom(languageManager.getFont(), size: 16))
                                        .fontWeight(selectedTab == tab ? .bold : .regular)
                                        .foregroundStyle(colorScheme == .light ? .black : .white)
                                    Rectangle()
                                        .fill(selectedTab == tab ? .secon : .clear)
                                        .frame(height: 4)
                                        .cornerRadius(2)
                                }
                                .frame(width: 101,height: 35)
                            }
                        }
                    }
                }
                // notification header (mark all as read)
                HStack{
                    Text("Recents")
                        .font(.custom(languageManager.getFont(), size: 16))
                        .fontWeight(.semibold)
                    Spacer()
                    
                    Button{
                        // action to mark all as read
                    }label: {
                        Text("Mark all as read")
                            .font(.custom(languageManager.getFont(), size: 14))
                            .foregroundStyle(.secon)
                    }
                }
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
    }
}

// notification tab
enum NotificationTab: String, CaseIterable{
    case all = "All"
    case myRequest = "My Request"
    case permission = "Permission"
    case leave = "Leave"
    case overtime = "Overtime"
}

#Preview {
    NotificationView()
        .environmentObject(LanguageManager.shared)
}
