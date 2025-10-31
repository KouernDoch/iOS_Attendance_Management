import SwiftUI

struct SetRulesView: View {
    @EnvironmentObject var languageManager: LanguageManager
    var body: some View {
        ScrollView{
            VStack(alignment: .leading, spacing: 12){
                VStack(spacing: 0){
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
                .background(Color.whi)
                .cornerRadius(12)
                .shadow(color: Color.black.opacity(0.1),radius: 2, x: 0, y: 1)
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
        .contentShape(Rectangle())
    }
}

struct RuleEditorScreen: View {
    @EnvironmentObject var languageManager: LanguageManager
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
                            .background(Color.whi)
                            .cornerRadius(10)
                            .shadow(color: .black, radius: 1)
                        if text.isEmpty {
                            Text(languageManager.localizedString(forKey: placeholder))
                                .foregroundStyle(.gray)
                                .padding(16)
                        }
                    }
                }
                Button(action: {}){
                    Text(languageManager.localizedString(forKey: "Save rule"))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.prime)
                        .cornerRadius(10)
                }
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


