import SwiftUI

struct SetRulesView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme : ColorScheme
    var body: some View {
        ScrollView{
            VStack(alignment: .leading, spacing: 12){
                VStack(spacing: 0) {
                    NavigationLink(destination: RuleEditorScreen(title: "Set Overtime Rule", fieldTitle: "Overtime rule", placeholder: "Add your overtime rule")) {
                        RulesRow(title: "Set Overtime Rule", subtitle: "Set and edit permission rule")
                    }
                    NavigationLink(destination: RuleEditorScreen(title: "Set Attendance Rule", fieldTitle: "Attendance rule", placeholder: "Add your attendance rule")) {
                        RulesRow(title: "Set Attendance Rule", subtitle: "Set and edit attendance rule")
                    }
                    NavigationLink(destination: RuleEditorScreen(title: "Set Permission Rule", fieldTitle: "Permission rule", placeholder: "Add your permission rule")) {
                        RulesRow(title: "Set Permission Rule", subtitle: "Set and edit overtime rule")
                    }
                }
                .padding(12)
                .background(colorScheme == .dark ? Color.clear : Color.white)
                .overlay {
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(colorScheme == .dark ? Color.white.opacity(0.6) : Color.gray.opacity(0.3), lineWidth: 1)
                }
                .cornerRadius(16)
            }
            .padding()
            
        }
        .navigationTitle(Text(languageManager.localizedString(forKey: "Set Rules")))
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct RulesRow: View {
    @EnvironmentObject var languageManager: LanguageManager
    
    let title: String
    let subtitle: String
    var body: some View {
        HStack(spacing: 12){
            VStack(alignment: .leading, spacing: 6){
                Text(languageManager.localizedString(forKey: title))
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .title3).pointSize))
                    .foregroundColor(Color.blac)
                Text(languageManager.localizedString(forKey: subtitle))
                    .foregroundStyle(.gray)
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(Color.gra)
        }
        .padding(.vertical, 10)
    }
}

struct RuleEditorScreen: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    
    let title: String
    let fieldTitle: String
    let placeholder: String
    @State private var text: String = ""
    
    var body: some View {
        ScrollView{
            VStack(spacing: 16){
                VStack(alignment: .leading, spacing: 8){
                    Text(languageManager.localizedString(forKey: fieldTitle))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                    ZStack(alignment: .topLeading){
                        TextEditor(text: $text)
                            .frame(minHeight: 120)
                            .padding(8)
                            .overlay {
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(colorScheme == .dark ? Color.white.opacity(0.5) : Color.gray.opacity(0.3), lineWidth: 1)
                            }
                        
                        if text.isEmpty {
                            Text(languageManager.localizedString(forKey: placeholder))
                                .foregroundStyle(.gray)
                                .padding(16)
                        }
                    }
                }
                PrimaryButton(title: "Save rule", action: {
//                    print("snc\(title)")
//                    if title == "Permission Rule" {
//                        print("Permission")
//                    }else if title == "Attendance Rule"{
//                        print("Attendace")
//                    }else if title == "Overtime Rule"{
//                        print("Overtime")
//                    }
                })
            }
            .padding()
        }
        .navigationTitle(Text(languageManager.localizedString(forKey: title)))
        .navigationBarTitleDisplayMode(.inline)
    }
}
#Preview {
    SetRule()
        .environmentObject(LanguageManager.shared)
}


