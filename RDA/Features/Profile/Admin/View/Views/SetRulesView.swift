import SwiftUI

struct SetRulesView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme : ColorScheme
    @EnvironmentObject var vm: GenerationViewModel
    var genId: String?
    var body: some View {
        ZStack{
            Color.background.ignoresSafeArea(.all)
            ScrollView{
                VStack(alignment: .leading, spacing: 12){
                    VStack(spacing: 0) {
                        NavigationLink(destination: RuleEditorScreen(title: "Set Overtime Rule", fieldTitle: "Overtime rule", placeholder: "Add your overtime rule")
                        ) {
                            RulesRow(title: "Set Overtime Rule", subtitle: "Set and edit permission rule")
                        }
                        Divider()
                        NavigationLink(destination: RuleEditorScreen(title: "Set Attendance Rule", fieldTitle: "Attendance rule", placeholder: "Add your attendance rule")
                        ) {
                            RulesRow(title: "Set Attendance Rule", subtitle: "Set and edit attendance rule")
                        }
                        Divider()
                        NavigationLink(destination: RuleEditorScreen(title: "Set Permission Rule", fieldTitle: "Permission rule", placeholder: "Add your permission rule")
                        ) {
                            RulesRow(title: "Set Permission Rule", subtitle: "Set and edit overtime rule")
                        }
                        Divider()
                        NavigationLink(destination: RuleEditorScreen(title: "Set Checkin/Checkout Rule", fieldTitle: "Set Checkin/Checkout Rule", placeholder: "Add your checkin/checkout rule")
                        ) {
                            RulesRow(title: "Set checkin/checkout Rule", subtitle: "Set and edit checkin/checkout rule")
                        }
                    }
                    .padding()
                    .overlay {
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(colorScheme == .dark ? Color.gray.opacity(0.5) : Color.clear, lineWidth: 2)
                    }
                    .background(colorScheme == .dark ? Color.clear : Color.white)
                    .cornerRadius(16)
                    .padding(.horizontal)
                }
            }
        }
        .navigationTitle(Text(languageManager.localizedString(forKey: "Set Rules")))
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct RulesRow: View {
    @EnvironmentObject var languageManager: LanguageManager
    @EnvironmentObject var vm: GenerationViewModel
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
        .padding()
    }
}

#Preview{
    RuleEditorScreen(title: "Hello", fieldTitle: "New", placeholder: "Hooo")
        .environmentObject(LanguageManager.shared)
}

struct RuleEditorScreen: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    @StateObject var vm = GenerationViewModel()
    
    let title: String
    let fieldTitle: String
    let placeholder: String
    @State private var text: String = ""
    
    var body: some View {
        ZStack{
            Color.background.ignoresSafeArea(.all)
            ScrollView{
                VStack(spacing: 16){
                    VStack(alignment: .leading, spacing: 8){
                        VStack(alignment: .leading){
                            Text(LanguageManager.shared.localizedString(forKey: "policy_title"))
                                .font(.custom(LanguageManager.shared.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                            TextFieldBase(value: $vm.policyTitle, label: "eg., Overtime rule for student")
                        }
                        .padding()
                        .buttonStyle(PlainButtonStyle())
                        .overlay {
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(colorScheme == .dark ? Color.gray.opacity(0.5) : Color.clear, lineWidth: 2)
                        }
                        .background(colorScheme == .dark ? Color.clear : Color.white)
                        .cornerRadius(16)
                        
                        VStack(alignment: .leading){
                            Text(LanguageManager.shared.localizedString(forKey: "policy_title"))
                                .font(.custom(LanguageManager.shared.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                            TextFieldBase(value: $vm.policyTitle, label: "eg., Overtime rule for student")
                        }
                        .padding()
                        .buttonStyle(PlainButtonStyle())
                        .overlay {
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(colorScheme == .dark ? Color.gray.opacity(0.5) : Color.clear, lineWidth: 2)
                        }
                        .background(colorScheme == .dark ? Color.clear : Color.white)
                        .cornerRadius(16)
                        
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
                        
                    })
                }
                .padding()
            }
            .navigationTitle(Text(languageManager.localizedString(forKey: title)))
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
#Preview {
    SetRule()
        .environmentObject(LanguageManager.shared)
}
