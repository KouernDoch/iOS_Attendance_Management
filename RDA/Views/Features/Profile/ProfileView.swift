import SwiftUI
import UIKit
struct ProfileView: View{
    @EnvironmentObject var languageManager: LanguageManager
    @StateObject var authViewModel = AuthViewModel()
    @StateObject var  policyViewModel = PolicyViewModel()
    @Environment(\.colorScheme) var colorScheme
    
    @State var isPushNotification: Bool = false
    @State var isShowChangeLanguage: Bool = false
    @StateObject private var auth = Authentication.shared
    @State var role: String = "Student"
    @State var imageUrl: String = "https://ik.imagekit.io/vfwwuqb8c/student5.png?updatedAt=1760629751498"
    @State var name: String = "Nhanh Kimson"
    @State var email: String = "nhanhkimson.kshrd@gmail.com"
    
    @State var expandedPolicyId: UUID? = nil
    @State var hint: String = "Select"
    @State private var scrollOffset: CGFloat = 0
    @State private var isScrollingUp: Bool = false
    
    var body: some View {
        NavigationStack{
            VStack(alignment: .leading){
                List{
                                        Text(languageManager.localizedString(forKey: "profile"))
                                            .font(.custom(languageManager.getFont(),
                                                          size: UIFont.preferredFont(forTextStyle: .title1).pointSize))
                                            .listRowBackground(Color.clear)
                    VStack(alignment: .leading){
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
                            Spacer()
                            HStack{
                                Image(getLanguageName(identifier:  languageManager.currentLocale.identifier))
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 24, height: 24)
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .opacity(0.5)
                            }
                        }
                        .buttonStyle(PlainButtonStyle())
                        .sheet(isPresented: $isShowChangeLanguage) {
                            ChanngeLanguageItem()
                        }
                        NavigationLink{
                            Text("Change password")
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
                    .listRowSeparator(.hidden)
                    .listRowSpacing(8)
                    Section {
                        ForEach(policyViewModel.mockPolicies){ policy in
                            DropDownMenu(
                                isExpanded: Binding(
                                    get: { expandedPolicyId == policy.id },
                                    set: { isExpanded in
                                        if isExpanded {
                                            expandedPolicyId = policy.id
                                        } else {
                                            expandedPolicyId = nil
                                        }
                                    }
                                ),
                                hint: policy.policy,
                                icon: policy.icon,
                                policyInfo: policy.policyInfo,
                                content: {
                                    DropDownContent(policy: policy.policyContent)
                                }
                            )
                        }
                    }  header: {
                        Text(languageManager.localizedString(forKey: "policy"))
                            .font(.custom(languageManager.getFont(),
                                          size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                    }
                    
                    Button(action: {
                        auth.logout()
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
                .listRowSpacing(8)
                .scrollContentBackground(.hidden)
            }
            .navigationTitle(isScrollingUp ? languageManager.localizedString(forKey: "profile") : "")
            .background(
                GeometryReader { geometry in
                    Color.clear
                        .preference(key: ScrollOffsetPreferenceKey.self, value: geometry.frame(in: .named("scroll")).minY)
                }
            )
            .onPreferenceChange(ScrollOffsetPreferenceKey.self) { value in
                let newOffset = value
                withAnimation(.easeInOut(duration: 0.1)) {
                    isScrollingUp = newOffset < scrollOffset && newOffset < -50
                }
                scrollOffset = newOffset
            }
            .coordinateSpace(name: "scroll")
        }
        .onAppear {
            loadUserData()
        }
    }
    
    
    private func loadUserData() {
        if let user = authViewModel.getCurrentUserFromDefaults() {
            role = user.userInfo.role.capitalized
            name = user.fullName
            email = user.email
            imageUrl = user.userInfo.imageURL
        }
    }
}
    #Preview {
        ContentView()
            .environmentObject(LanguageManager.shared)
    }


func getLanguageName(identifier: String)-> String{
    switch identifier{
    case "en": return "English"
    case "km": return "Khmer"
    case "ko": return "Korean"
    default: return "English"
    }
}

struct ScrollOffsetPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}


