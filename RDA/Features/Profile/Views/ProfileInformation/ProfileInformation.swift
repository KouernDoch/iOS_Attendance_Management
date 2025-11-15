import SwiftUI
struct ProfileInformation: View {
    @EnvironmentObject var languageManager: LanguageManager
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
                        .font(.custom(languageManager.getFont(),
                                      size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                }
                Spacer()
            }
            if role != .admin {
                RulesDescription(role: role)
            }else{
//                ForEach(AdminProfileList.adminProfileList) { item in
                    AdminProfileListView(user: user)
//                }
            }
        }
    }
}
#Preview {
    ProfileStaffView()
        .environmentObject(LanguageManager.shared)
}

struct AdminProfileListView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) private var colorScheme
    var user: UserInfo?
    var body: some View {
        VStack{
            Divider()
            AdminProfileListRow(user: user)
            Spacer()
            AdminProfileListRow(user: user)
            Divider()
            AdminProfileListRow(user: user)
        }
        
    }
}
struct AdminProfileListRow: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) private var colorScheme
    var user: UserInfo?
    var body: some View {
        HStack(spacing: 12){
            Image("bell")
                .resizable()
                .scaledToFit()
                .frame(width: 24, height: 24)
            VStack(alignment: .leading){
                Text(user?.phoneNumber ?? "Unknown")
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                Text(user?.joined ?? "Unknown")
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                    .opacity(0.5)
            }
        }
    }
}


struct AdminProfileList: Identifiable {
    let id = UUID()
    var iconLight: String?
    var iconDark: String?
    var icon: String
    var title: String
    var description: String
    
    func iconForColorScheme(_ colorScheme: ColorScheme) -> String {
        if let light = iconLight, let dark = iconDark {
            return colorScheme == .dark ? light : dark
        }
        return icon
    }
    
    static var adminProfileList: [AdminProfileList] = [
        AdminProfileList(iconLight: "phone_light", iconDark: "phone", icon: "phone", title: "Phone", description: "096 999 7777"),
        AdminProfileList(iconLight: "location_light", iconDark: "location", icon: "location", title: "Location", description: "Phnom Penh"),
        AdminProfileList(iconLight: "calendar_light", iconDark: "calendar", icon: "calendar", title: "Joined", description: "13-Nov-2023"),
    ]
}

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
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.prime.opacity(0.1))
                    .stroke(Color.blue.opacity(0.9), lineWidth: 1)
            )
        }
    }
}
