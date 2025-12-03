import SwiftUI

enum NotificationTabStaff: String, CaseIterable{
    case all = "all"
    case myRequest = "my_request"
    case permission = "permission"
    case leave = "leave"
    case overtime = "overtime"
    case announcement = "announcement"
}

struct StaffNotificationTab: View{
    @Namespace private var namespace
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var languageManager: LanguageManager
    @Binding var selectedTab: NotificationTabStaff
    
    @Binding var allNoticBadge: Int?
    @Binding var myReqNoticBadge: Int?
    @Binding var permissionNoticBadge: Int?
    @Binding var leaveNoticBadge: Int?
    @Binding var overtimeNoticBadge: Int?
    @Binding var announcementNoticBadge: Int?
    
    @ObservedObject var viewModel: StaffNotificationViewModel
    
    func badgeCount(for staffTab: NotificationTabStaff) -> Int {
        
        switch staffTab {
            case .all:
                return allNoticBadge ?? 0
            case .myRequest:
                return myReqNoticBadge ?? 0
            case .permission:
                return permissionNoticBadge ?? 0
            case .leave:
                return leaveNoticBadge ?? 0
            case .overtime:
                return overtimeNoticBadge ?? 0
            case .announcement:
                return announcementNoticBadge ?? 0
            }
        
    }

    var body: some View{
        VStack(alignment: .leading, spacing: 0){
            ScrollViewReader{ proxy in
                ScrollView(.horizontal, showsIndicators: false){
                HStack(spacing: 16){
                    ForEach(NotificationTabStaff.allCases, id: \.self){ tab in
                        Button{
                            withAnimation {
                                selectedTab = tab
                                proxy.scrollTo(tab, anchor: .center)
                            }
                        }label: {
                            VStack(spacing: 4){
                                HStack{
                                    Text( languageManager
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
                                        if badgeCount(for: tab) > 9 {
                                            Text("9+")
                                                .frame(width: 22, height: 22)
                                                .background(.red)
                                                .foregroundStyle(.white)
                                                .cornerRadius(50)
                                        }else{Text("\(badgeCount(for: tab))")
                                                .frame(width: 25, height: 22)
                                                .background(.red)
                                                .foregroundStyle(.white)
                                                .cornerRadius(50)
                                        }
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
