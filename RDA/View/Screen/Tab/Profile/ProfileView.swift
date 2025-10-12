import SwiftUI
import UIKit
struct ProfileView: View{
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @StateObject private var viewModel = UserViewModel()
    @State var isPushNotification: Bool = false
    @State var isShowChangeLanguage: Bool = false
    @StateObject private var auth = Authentication.shared
    
    var body: some View {
        NavigationStack{

        VStack(alignment: .leading){
            Text(languageManager.localizedString(forKey: "profile"))
                .font(.custom(languageManager.getFont(),
                              size: UIFont.preferredFont(forTextStyle: .title1).pointSize))
                .padding(.horizontal)
                List{
                    VStack{
                        ProfileInformation()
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
                    Button(action: {
//                        auth.logout()
                    }, label: {
                        HStack(alignment: .center){
                            Spacer()
                            Image(systemName: "iphone.and.arrow.right.outward")
                            Text("logout")
                            Spacer()
                        }
                    })
                    .buttonStyle(CustomButtonStyle())
                    .font(.custom(languageManager.getFont(),
                                  size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                    .listRowBackground(Color.error)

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


struct ProfileInformation: View {
    @EnvironmentObject var languageManager: LanguageManager
    var body: some View {
        HStack{
            VStack{
                Button(action: {}, label: {
                    ZStack{
                        Image("student5")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 65, height: 65)
                            .cornerRadius(.infinity)
                        VStack{
                            Image(systemName: "camera")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 12, height: 12)
                                .foregroundStyle(Color.black)
                        }
                        .padding(5)
                        .background(Color.white)
                        .cornerRadius(.infinity)
                        .offset(x: 22, y: 22)
                    }
                })
                .buttonStyle(CustomButtonStyle())
            }
            VStack(alignment: .leading, spacing: 8){
                HStack(spacing: 24){
                    Text("Nhanh Kimson")
                    Text("Student")
                        .font(.custom(languageManager.getFont(),
                                      size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                        .padding(4)
                        .background(Color.secon.opacity(0.8))
                        .cornerRadius(8)
                }
                Text("nhanhkimson.kshrd@gmailcom")
                    .foregroundColor(Color.gray)
                    .font(.custom(languageManager.getFont(),
                                  size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))

            }
        }

    }
}
