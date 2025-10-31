import SwiftUI
struct SetRule: View {
    @StateObject var  policyViewModel = PolicyViewModel()
    @State private var expandedSection: String? = nil
    var body: some View {
        NavigationStack{
            ScrollView{
                VStack(spacing: 12){
                    TimeSettingsSection(expandedSection: $expandedSection)
                    WarningAlertSettingsSection(expandedSection: $expandedSection)
                    DropDownMenu(
                        isExpanded: Binding(get: { expandedSection == "message" }, set: { expandedSection = $0 ? "message" : nil }),
                        hint: "Set warning message",
                        icon: "time",
                        policyInfo: "You can set your rules",
                        content: { Text("Coming soon") }
                    )
                    .padding(12)
                    .background(Color.whi)
                    .cornerRadius(12)
                    .shadow(radius: 2)
                    CardLinkRow()
                    NotificationSettingsSection()
                    WarningChannelsSection()
                }
                .padding()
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
