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
                    .listRowSeparator(.hidden)
                    .listRowSpacing(8)
                    
                    Section {
                        DropDownMenu(isExpanded: $isExpanded, hint: $hint, content: {
                            DropDownContent()
                        })
                    }  header: {
                        Text(languageManager.localizedString(forKey: "policy"))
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
                .listRowSpacing(8)
                .scrollContentBackground(.hidden)
            }
        }
    }
}
#Preview {
    ContentView()
        .environmentObject(LanguageManager.shared)
}
struct DropDownContent: View {
    var policyContent = PolicyItem.sample
    var body: some View {
        VStack(spacing: 16){
            ForEach(policyContent, id: \.icon){ policy in
                PolicyContent(icon: policy.icon, content: policy.policyContent)
            }
        }
        .opacity(0.6)
        .frame(width: .infinity)
        .padding(12)
        .overlay{
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.gra)
        }
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

struct PolicyContent: View {
    var icon: String?
    var content: String?
    var body: some View {
        HStack{
            Image(systemName: icon ?? "exclamationmark.triangle")
                .foregroundStyle(Color.error)
            Text(content ?? "")
        }

    }
}


struct PolicyItem {
    var icon: String?
    var policyContent: String?

    init(icon: String? = nil, policyContent: String? = nil) {
        self.icon = icon
        self.policyContent = policyContent
    }

    static var sample: [PolicyItem] = [
        PolicyItem(icon: "exclamationmark.triangle", policyContent: "Late will be deducted score 0.75"),
        PolicyItem(icon: "exclamationmark.triangle", policyContent: "Take leave will be deducted score 1"),
        PolicyItem(icon: "exclamationmark.triangle", policyContent: "Go outside or leave early under 2 hours will be deducted score 0.5, but 2 hours up deduct score 1"),
        PolicyItem(icon: "exclamationmark.triangle", policyContent: "Warning in 1/3 subject in the same month, allowance deduct 50%."),
        PolicyItem(icon: "exclamationmark.triangle", policyContent: "Warning in 2/3 subject in the same month, allowance deduct 100%."),
        PolicyItem(icon: "exclamationmark.triangle", policyContent: "Warning in 3/3 subject in the same month, you can not continue scholarship.")]
}
