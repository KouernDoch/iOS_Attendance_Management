import SwiftUI
struct PolicySection: View {
    @EnvironmentObject var languageManager: LanguageManager
    @ObservedObject var policyViewModel: PolicyViewModel
    
    @State var expandedPolicyId: String? = nil
    @State var hint: String = "Select"
    var body: some View {
        Section {
            if policyViewModel.isLoading{
                ForEach(0...4, id: \.self){ index in
                    SkeletonPolicyView()
                }
            }else if let items = policyViewModel.ruleModelPayload?.items, !items.isEmpty {
                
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
                    }else{
                        if let error = policyViewModel.errorMessage{
                            ErrorMessage(message: error)
                        }
                    }
                }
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
struct SkeletonPolicyView: View {
    var body: some View {
        HStack{
            SkeletonView(shape: RoundedRectangle(cornerRadius: 12))
                .frame(width: 42, height: 42)
            VStack{
                SkeletonView(shape: RoundedRectangle(cornerRadius: 12))
                SkeletonView(shape: RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding()
        .frame(height: 82)
        .background(Color.whi)
        .overlay {
            RoundedRectangle(cornerRadius: 15)
                .stroke(Color.gra.opacity(0.3), style: StrokeStyle(lineWidth: 1))
        }
        .clipShape(RoundedRectangle(cornerRadius: 15))
    }
}
