import SwiftUI

enum NotificationTabStudent: String, CaseIterable{
    case all = "all"
    case myRequest = "my_request"
    case permission = "permission"
    case leave = "leave"
    case overtime = "overtime"
}

enum NotificationTabAdmin: String, CaseIterable{
    case all = "all"
    case permission = "permission'"
    case leave = "leave"
    case overtime = "overtime"
}

enum NotificationTabStaff: String, CaseIterable{
    case all = "all"
    case myRequest = "my_request"
    case permission = "permission"
    case leave = "leave"
    case overtime = "overtime"
}

struct NotificationTab<T: CaseIterable & Hashable & RawRepresentable>: View where T.RawValue == String, T.AllCases: RandomAccessCollection {
    
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var languageManager: LanguageManager
    @Binding var selectedTab: T
    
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
                                Text(tab.rawValue)
                                    .font(.custom(languageManager.getFont(), size: 16))
                                    .fontWeight(selectedTab == tab ? .bold : .regular)
                                    .foregroundStyle(colorScheme == .light ? .black : .white)
                                Rectangle()
                                    .fill(selectedTab == tab ? .secon : .clear)
                                    .frame(height: 4)
                                    .cornerRadius(2)
                            }
                            .frame(width: 100,height: 35)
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
            Text("recently")
                .font(.custom(languageManager.getFont(), size: 16))
                .fontWeight(.semibold)
            Spacer()
            
            Button{
                // action to mark all as read
            }label: {
                Text("mark_all_as_read")
                    .font(.custom(languageManager.getFont(), size: 14))
                    .foregroundStyle(.secon)
            }
        }
        
    }
}

