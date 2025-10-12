import SwiftUI
import UIKit
struct ProfileView: View{
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @StateObject private var viewModel = UserViewModel()
    @State var isPushNotification: Bool = false
    @State var isShowChangeLanguage: Bool = false
    
    var body: some View {
        VStack(alignment: .leading){
            Text(languageManager.localizedString(forKey: "profile"))
                .font(.custom(languageManager.getFont(),
                              size: UIFont.preferredFont(forTextStyle: .title1).pointSize))
                .padding(.horizontal)
            NavigationStack{
                List{
                    VStack{
                        HStack{
                            Image("Khmer")
                                .resizable()
                                .scaledToFill()
                                .frame(width: 65, height: 65)
                                .cornerRadius(.infinity)
                            
                        }
                        .background(Color.white)
                    }
                    .background(Color.clear)
                    .listRowInsets(.none)
                    Section {
                        Toggle(isOn: $isPushNotification, label: {
                            ListItem(
                                icon: "bell",
                                name: "push_notification",
                                description: "allow_permission_to_get_more_information"
                            )
                            .environmentObject(LanguageManager.shared)
                        })
                        .tint(.prime)
                        
                        Button {
                            isShowChangeLanguage = true
                        } label: {
                            ListItem(icon: "globe", name: "languages", description: "choose_your_preferred_language")
                        }
                        .buttonStyle(PlainButtonStyle())
                        .sheet(isPresented: $isShowChangeLanguage) {
                            ChanngeLanguageItem()
                        }
                        
                        NavigationLink{
                            Text("")
                        } label: {
                            ListItem(icon: "key", name: "change_password", description: "You_can_change_your_current_password")
                        }
                    } header: {
                        Text(languageManager.localizedString(forKey: "settings"))
                            .font(.custom(languageManager.getFont(),
                                          size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                    }
                }
                
                .scrollContentBackground(.hidden)
                .listRowSpacing(10)
            }
        }
    }
}
#Preview {
    ProfileView()
        .environmentObject(LanguageManager.shared)
}
