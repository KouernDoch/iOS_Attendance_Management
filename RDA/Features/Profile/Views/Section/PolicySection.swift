import SwiftUI
struct PolicySection: View {
    @EnvironmentObject var languageManager: LanguageManager
    var policies: [PolicyModel]
    @State var expandedPolicyId: String? = nil
    @State var hint: String = "Select"
    
    @StateObject var policyViewModel = PolicyViewModel()
    var body: some View {
        Section {
            if let error = policyViewModel.errorMessage{
                ErrorMessage(message: error)
            }
            
            if let items = policyViewModel.ruleModelPayload?.items, !items.isEmpty {
                
                ForEach(items, id: \.ruleID) { policy in
                    if let ruleInfo = policy.ruleInfo,
                       let icon = policy.ruleInfo?.icon,
                       let policyTitle = ruleInfo.policyTitle,
                       let policyDescription = ruleInfo.policyDescription,
                       let policyItems = ruleInfo.policyItems {
                        
                        DropDownMenu(
                            isExpanded: Binding(
                                get: { expandedPolicyId == policy.ruleID },
                                set: { isExpanded in
                                    if isExpanded {
                                        expandedPolicyId = policy.ruleID
                                    } else {
                                        expandedPolicyId = nil
                                    }
                                }
                            ),
                            hint: policyTitle,
                            icon: icon,
                            policyInfo: policyDescription,
                            content: {
                                DropDownContent(policy: policyItems)
                            }
                        )
                        .padding()
                        .background(Color.whi)
                        .overlay {
                            RoundedRectangle(cornerRadius: 15)
                                .stroke(Color.gra.opacity(0.3), style: StrokeStyle(lineWidth: 1))
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 15))
                    }
                }
            }
        }  header: {
            Text(languageManager.localizedString(forKey: "policy"))
                .font(.custom(languageManager.getFont(),
                              size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
        }
        .textCase(nil)
        .onAppear{
            Task{
                await policyViewModel.getAllRule()
            }
        }
    }
}
#Preview{
    ContentView()
        .environmentObject(LanguageManager.shared)
}
