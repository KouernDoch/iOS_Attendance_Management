import SwiftUI
import UIKit
struct ProfileView: View{
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @State var isPushNotification: Bool = false
    @State var isShowChangeLanguage: Bool = false
    @StateObject private var auth = Authentication.shared
    @State var role: String = "Student"
    @State var imageUrl: String = "student4"
    @State var name: String = "Nhanh Kimson"
    @State var email: String = "nhanhkimson.kshrd@gmail.com"
    
    @State var isExpanded: Bool = false
    @State var hint: String = "Select"
    
    var body: some View {
        NavigationStack{
                VStack(alignment: .leading){
                    List{
                        Text(languageManager.localizedString(forKey: "profile"))
                                            .font(.custom(languageManager.getFont(),
                                                          size: UIFont.preferredFont(forTextStyle: .title1).pointSize))
                            .listRowBackground(Color.clear)
                    VStack(alignment: .trailing){
                        ProfileInformation(role: $role, imageUrl: $imageUrl, name: $name, email: $email)
                            .frame(maxWidth: .infinity)
                    }
                    .listRowInsets(.none)
                    .padding(.vertical, 6)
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
                        
                        NavigationLink{
                            ColorSchemePicker()
                        } label: {
                            ListItem(icon: "paintpalette.fill", name: "appearance", description: "appearance_description")
                        }
                    } header: {
                        Text(languageManager.localizedString(forKey: "settings"))
                            .font(.custom(languageManager.getFont(),
                                          size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                    }
                    Section {
                        DropDownMenu(isExpanded: $isExpanded, hint: $hint, content: {
                                Text("NEw")
                            })
                    }  header: {
                        Text(languageManager.localizedString(forKey: "settings"))
                            .font(.custom(languageManager.getFont(),
                                          size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                    }
                    
                    Button(action: {
                        //                        auth.logout()
                    }, label: {
                        HStack(alignment: .center){
                            Spacer()
                            Image(systemName: "iphone.and.arrow.right.outward")
                            Text(languageManager.localizedString(forKey:  "logout"))
                                .font(.custom(languageManager.getFont(),
                                              size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                            Spacer()
                        }
                        .foregroundStyle(Color.white)
                    })
                    .buttonStyle(CustomButtonStyle())
                    .font(.custom(languageManager.getFont(),
                                  size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                    .listRowBackground(Color.error)
                    
                }
                    .scrollIndicators(.hidden)
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
                .listRowSpacing(8)
                .listSectionSpacing(30)
            }
        }
    }
}
#Preview {
    ContentView()
        .environmentObject(LanguageManager.shared)
}
