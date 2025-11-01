import SwiftUI
struct SetRule: View {
    @StateObject var  policyViewModel = PolicyViewModel()
    @State private var expandedSection: String? = nil
    @Environment(\.colorScheme) var colorScheme : ColorScheme
    
    @State private var text: String = ""
    let placeholder: String = "add your message"
    
    @StateObject var languageManager = LanguageManager()
    
    var body: some View {
        NavigationStack{
            ZStack {
                Color(colorScheme == .light ? Color.background : Color.clear).ignoresSafeArea(.all)
                ScrollView{
                    VStack(spacing: 12){
                        TimeSettingsSection(expandedSection: $expandedSection)
                        WarningAlertSettingsSection(expandedSection: $expandedSection)
                        DropDownMenu(
                            isExpanded: Binding(get: { expandedSection == "message" }, set: { expandedSection = $0 ? "message" : nil }),
                            hint: "Set warning message",
                            icon: "setRuleWarning",
                            policyInfo: "You can set your rules",
                            size: 27,
                            content: {
                                ZStack(alignment: .topLeading){
                                    TextEditor(text: $text)
                                        .frame(minHeight: 120)
                                        .padding(8)
                                        .overlay {
                                            if colorScheme == .dark{
                                                RoundedRectangle(cornerRadius: 16)
                                                    .stroke(Color.white.opacity(0.3), lineWidth: 1)
                                            } else if colorScheme == .light {
                                                RoundedRectangle(cornerRadius: 16)
                                                    .stroke(Color.black.opacity(0.3), lineWidth: 1)

                                            }
                                        }
                                    if text.isEmpty {
                                        Text(languageManager.localizedString(forKey: placeholder))
                                            .foregroundStyle(.gray)
                                            .padding(16)
                                    }
                                }
                            }
                        )
                        .padding()
                        .overlay {
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(colorScheme == .dark ? Color.gray.opacity(0.5) : Color.clear, lineWidth: 2)
                        }
                        .background(colorScheme == .dark ? Color.clear : Color.white)
                        .cornerRadius(16)
                        
                        CardLinkRow()
                        NotificationSettingsSection()
                        WarningChannelsSection()
                    }
                    .padding()
                }
                .scrollIndicators(.hidden)
            }
        }
    }
}
#Preview{
    SetRule()
        .environmentObject(LanguageManager.shared)
}


//DropDownMenu(
//    isExpanded: Binding(
//        get: { expandedPolicyId == policy.id },
//        set: { isExpanded in
//            if isExpanded {
//                expandedPolicyId = policy.id
//            } else {
//                expandedPolicyId = nil
//            }
//        }
//    ),
//    hint: policy.policy,
//    icon: policy.icon,
//    policyInfo: policy.policyInfo,
//    content: {
//        DropDownContent(policy: policy.policyContent)
//    }
//)

// file now composes modular sections; component implementations moved to their own files for maintainability
