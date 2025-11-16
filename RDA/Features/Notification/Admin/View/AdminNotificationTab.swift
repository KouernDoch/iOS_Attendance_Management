import SwiftUI

enum NotificationTabAdmin: String, CaseIterable{
    case all = "all"
    case permission = "permission"
    case leave = "leave"
    case overtime = "overtime"
}

struct AdminNotificationTab: View{
    @Namespace private var namespace
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var languageManager: LanguageManager
    @Binding var selectedTab: NotificationTabAdmin
    
    @Binding var allNoticBadge: Int?
    @Binding var myReqNoticBadge: Int?
    @Binding var permissionNoticBadge: Int?
    @Binding var leaveNoticBadge: Int?
    @Binding var overtimeNoticBadge: Int?
    
    @ObservedObject var viewModel = AdminNotificationViewModel()
    
    @StateObject private var notifications = AdminNotificationViewModel()
    
    func badgeCount(for adminTab: NotificationTabAdmin) -> Int {
        
        switch adminTab {
            case .all:
                return allNoticBadge ?? 0
            case .permission:
                return permissionNoticBadge ?? 0
            case .leave:
                return leaveNoticBadge ?? 0
            case .overtime:
                return overtimeNoticBadge ?? 0
            }
        
    }

    var body: some View{
        VStack(alignment: .leading, spacing: 0){
            ScrollViewReader{ proxy in
                ScrollView(.horizontal, showsIndicators: false){
                HStack(spacing: 16){
                    ForEach(NotificationTabAdmin.allCases, id: \.self){ tab in
                        Button{
                            withAnimation {
                                selectedTab = tab
                                proxy.scrollTo(tab, anchor: .center)
                            }
                        }label: {
                            VStack(spacing: 4){
                                HStack{
                                    Text(languageManager
                                        .localizedString(forKey: tab.rawValue))
                                        .font(
                                            .custom(
                                                languageManager.getFont(),
                                                size: 16
                                            )
                                        )
                                        .fontWeight(
                                            selectedTab == tab ? .bold : .regular
                                        )
                                        .foregroundStyle(
                                            colorScheme == .light ? .black : .white
                                        )
                                        .padding(.horizontal,5)
                                    if badgeCount(for: tab) != 0 {
                                        Text("\(badgeCount(for: tab))")
                                            .frame(width: 20, height: 20)
                                            .background(.red)
                                            .foregroundStyle(.white)
                                            .cornerRadius(50)
                                    }
                                }
                                Rectangle()
                                    .fill(selectedTab == tab ? .secon : .clear)
                                    .frame(height: 4)
                                    .cornerRadius(2)
                            }
                            .padding(.horizontal, 6)
                            // .frame(width: 150,height: 35)
                        }
                        .id(tab)
                    }
                }
                .padding(.vertical)
                }
                .onChange(of: selectedTab) { _ ,newValue in
                withAnimation {
                    proxy.scrollTo(newValue, anchor: .center)
                }
                }
            }
        
        // notification header (mark all as read)
        HStack{
            Text(languageManager.localizedString(forKey: "recently"))
                .font(.custom(languageManager.getFont(), size: 16))
                .fontWeight(.semibold)
            Spacer()
            
            Button{
                Task {
                    await viewModel.updateNotificationStatusAll()
                }
            }label: {
                Text(languageManager.localizedString(forKey:  "mark_all_as_read"))
                    .font(.custom(languageManager.getFont(), size: 14))
                    .foregroundStyle(.secon)
            }
        }
        }
        
    }
}

