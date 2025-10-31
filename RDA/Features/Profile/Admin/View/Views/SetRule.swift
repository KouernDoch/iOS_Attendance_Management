import SwiftUI
struct SetRule: View {
    @StateObject var  policyViewModel = PolicyViewModel()
    @State private var expandedSection: String? = nil
    @Environment(\.colorScheme) var colorScheme : ColorScheme
    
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
                            content: { Text("Coming soon") }
                        )
                        .padding()
                        .overlay {
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(colorScheme == .dark ? Color.gray.opacity(0.5) : Color.clear, lineWidth: 1)
                        }
                        .background(Color.white)
                        .cornerRadius(16)
                        
                        CardLinkRow()
                        NotificationSettingsSection()
                        WarningChannelsSection()
                    }
                    .padding()
                }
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
