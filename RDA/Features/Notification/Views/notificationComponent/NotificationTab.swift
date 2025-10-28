import SwiftUI

enum NotificationTabStudent: String, CaseIterable{
    case all = "All"
    case myRequest = "My Request"
    case permission = "Permission"
    case leave = "Leave"
    case overtime = "Overtime"
}

enum NotificationTabAdmin: String, CaseIterable{
    case all = "All"
    case permission = "Permission'"
    case leave = "Leave"
    case overtime = "Overtime"
}

enum NotificationTabStaff: String, CaseIterable{
    case all = "All"
    case myRequest = "My Request"
    case permission = "Permission"
    case leave = "Leave"
    case overtime = "Overtime"
}

struct NotificationTab<T: CaseIterable & Hashable & RawRepresentable>: View where T.RawValue == String, T.AllCases: RandomAccessCollection {
    @Namespace private var namespace
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var languageManager: LanguageManager
    @Binding var selectedTab: T
    
    @State var allNoticBadge: Int?
    @State var myReqNoticBadge: Int?
    @State var permissionNoticBadge: Int?
    @State var leaveNoticBadge: Int?
    @State var overtimeNoticBadge: Int?
    
    @StateObject private var notifications = StudentNotificationViewModel()
    
    func badgeCount(for tab: T) -> Int {
        switch tab.rawValue {
        case "all":
            return allNoticBadge ?? 0
        case "my_request":
            return myReqNoticBadge ?? 0
        case "permission":
            return permissionNoticBadge ?? 0
        case "leave":
            return leaveNoticBadge ?? 0
        default:
            return overtimeNoticBadge ?? 0
        }
    }

    var body: some View{
        ScrollViewReader{ proxy in
            ScrollView(.horizontal, showsIndicators: false){
                HStack(spacing: 16){
                    ForEach(T.allCases, id: \.self){ tab in
                        Button{
                            withAnimation {
                                selectedTab = tab
                                proxy.scrollTo(tab, anchor: .center)
                            }
                        }label: {
                            VStack(spacing: 4){
                                HStack{
                                    Text(tab.rawValue)
                                        .font(.custom(languageManager.getFont(), size: 16))
                                        .fontWeight(selectedTab == tab ? .bold : .regular)
                                        .foregroundStyle(colorScheme == .light ? .black : .white)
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
//                            .frame(width: 150,height: 35)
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
            Text("Recently")
                .font(.custom(languageManager.getFont(), size: 16))
                .fontWeight(.semibold)
            Spacer()
            
            Button{
                // action to mark all as read
                for index in notifications.notificationsMockData.indices {
                        notifications.notificationsMockData[index].isRead = true
                    }
                    allNoticBadge = 0
                    myReqNoticBadge = 0
                    permissionNoticBadge = 0
                    leaveNoticBadge = 0
                    overtimeNoticBadge = 0
            }label: {
                Text("Mark All as Read")
                    .font(.custom(languageManager.getFont(), size: 14))
                    .foregroundStyle(.secon)
            }
        }
        
    }
}

