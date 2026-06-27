import SwiftUI
struct ProfileInformation: View {
    @EnvironmentObject var languageManager: LanguageManager
    @EnvironmentObject var adminProfileViewModel: ProfileAdminViewModel
    var role: UserRoles
    var imageUrl: String
    var name: String
    var email: String
    var user: UserInfo?
    @State var choosingPhoto: Bool = false
    var body: some View {
        VStack(alignment: .center, spacing: 16){
            HStack{
                VStack(alignment: .leading){
                    EditorView(imageUrl: imageUrl)
                        .environmentObject(adminProfileViewModel)
                }
                VStack(alignment: .leading, spacing: 8){
                    HStack(spacing: 24){
                        Text(name)
                        Text(String(describing: role).capitalizingFirstLetter())
                            .font(.custom(languageManager.getFont(),
                                          size: UIFont.preferredFont(forTextStyle: .caption1).pointSize))
                            .padding(.vertical, 4)
                            .padding(.horizontal, 8)
                            .background(Color.secon.opacity(0.1))
                            .foregroundStyle(Color.secon)
                            .cornerRadius(8)
                    }
                    Text(email)
                        .foregroundColor(Color.gray)
                        .font(.custom(languageManager.getEngilshFont(),
                                      size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                }
                Spacer()
            }
            if role != .admin {
//                RulesDescription(role: role)
            }else{
                AdminProfileListView(user: user)
            }
        }
    }
}

struct AdminProfileListView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) private var colorScheme
    var user: UserInfo?
    var body: some View {
//        VStack{
//            AdminProfileListRow(icon: "phone" ,name: languageManager.localizedString(forKey: "phone"), description: user?.phoneNumber)
//            AdminProfileListRow(icon: "location" ,name: languageManager.localizedString(forKey: "location"), description: user?.location)
//            AdminProfileListRow(icon: "calen" ,name: languageManager.localizedString(forKey: "jointed"), description: user?.joined)
//        }
        
    }
}
struct AdminProfileListRow: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) private var colorScheme
    var icon: String?
    var name: String?
    var description: String?
    var body: some View {
        Divider()
        HStack(spacing: 12){
            if colorScheme == .light{
                Image(icon ?? "")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
            }else{
                Image("\(icon ?? "")_light")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
            }
            VStack(alignment: .leading){
                Text(name ?? languageManager.localizedString(forKey: "unknown"))
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                Text(description ?? languageManager.localizedString(forKey: "unknown"))
                    .font(.custom(languageManager.getEngilshFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                    .opacity(0.5)
            }
            Spacer()
        }
    }
}


//struct AdminProfileList: Identifiable {
//    let id = UUID()
//    var iconLight: String?
//    var iconDark: String?
//    var icon: String
//    var title: String
//    var description: String
//        
//    static var adminProfileList: [AdminProfileList] = [
//        AdminProfileList(iconLight: "phone_light", iconDark: "phone", icon: "phone", title: "Phone", description: "096 999 7777"),
//        AdminProfileList(iconLight: "location_light", iconDark: "location", icon: "location", title: "Location", description: "Phnom Penh"),
//        AdminProfileList(iconLight: "calendar_light", iconDark: "calendar", icon: "calendar", title: "Joined", description: "13-Nov-2023"),
//    ]
//}

struct RulesDescription: View {
    @EnvironmentObject var languageManager: LanguageManager
    var role: UserRoles
    var body: some View {
        VStack{
            HStack{
                VStack{
                    Image("info")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 20, height: 20)
                        .padding(.top, 2)
                    Spacer()
                }
                Text(languageManager.localizedString(forKey: role == .student ? "student_info" : "staff_info"))
                    .font(.custom(languageManager.getFont(),
                                  size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                    .foregroundStyle(Color.secon.opacity(0.9))
            }
            .frame(maxWidth: .infinity)
            .padding()
//            .overlay(
//                RoundedRectangle(cornerRadius: 10)
//                    .fill(Color.prime.opacity(0.1))
//                    .stroke(Color.blue.opacity(0.9), lineWidth: 1)
//            )
        }
    }
}
