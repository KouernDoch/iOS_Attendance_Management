import SwiftUI
struct PolicySection: View {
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
                .padding()
                .background(Color.whi)
                .overlay {
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(Color.gra.opacity(0.3), style: StrokeStyle(lineWidth: 1))
                }
                .clipShape(                       RoundedRectangle(cornerRadius: 15))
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
