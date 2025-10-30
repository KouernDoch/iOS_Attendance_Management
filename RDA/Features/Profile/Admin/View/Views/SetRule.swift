import SwiftUI
struct SetRule: View {
    @StateObject var  policyViewModel = PolicyViewModel()
    var body: some View {
        VStack{
            SetRowSection(policies: policyViewModel.mockPolicies)
        }
    }
}

struct SetRowSection: View {
    @EnvironmentObject var languageManager: LanguageManager
    var policies: [PolicyModel]
    @State var expandedPolicyId: UUID? = nil
    @State var hint: String = "Select"
    var body: some View {
        Section {
            ForEach(policies){ policy in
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
        .textCase(nil)
    }
}
#Preview{
    ContentView()
        .environmentObject(LanguageManager.shared)
}
