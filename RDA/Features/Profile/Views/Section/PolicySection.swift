import SwiftUI
struct PolicySection: View {
    @EnvironmentObject var languageManager: LanguageManager
    @ObservedObject var policyViewModel: PolicyViewModel
    
    @Environment(\.colorScheme) private var colorScheme
    @State var expandedPolicyId: String? = nil
    
    var body: some View {
        Section {
            if policyViewModel.isLoading && policyViewModel.ruleItems.isEmpty {
                ForEach(0...4, id: \.self) { index in
                    SkeletonPolicyView()
                }
            } else if !policyViewModel.ruleItems.isEmpty {
                ForEach(policyViewModel.ruleItems, id: \.ruleID) { policy in
                    if let ruleInfo = policy.ruleInfo {
                        let icon = ruleInfo.icon
                        let policyTitle = ruleInfo.policyTitle ?? ""
                        let policyDescription = ruleInfo.policyDescription ?? ""
                        let policyItems = ruleInfo.policyItems ?? []
                        
                        let isExpandedBinding = Binding<Bool>(
                            get: { expandedPolicyId == policy.ruleID },
                            set: { isExpanded in
                                if isExpanded {
                                    expandedPolicyId = policy.ruleID
                                } else {
                                    expandedPolicyId = nil
                                }
                            }
                        )
                        
                        DropDownMenu(
                            isExpanded: isExpandedBinding,
                            hint: policyTitle,
                            icon: icon ?? "",
                            policyInfo: policyDescription,
                            content: {
                                DropDownContent(policy: policyItems)
                            }
                        )
                        .onAppear {
                            Task {
                                await policyViewModel.loadMoreIfNeeded(role: Authentication.shared.getRole()?.uppercased() ?? "", currentItem: policy)
                            }
                        }
                        .padding()
                        .overlay {
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(colorScheme == .dark ? Color.gray.opacity(0.5) : Color.clear, lineWidth: 2)
                        }
                        .background(colorScheme == .dark ? Color.clear : Color.white)
                        .cornerRadius(16)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                }
                .animation(.easeInOut(duration: 0.3), value: policyViewModel.ruleItems.count)
                                
                
                if policyViewModel.isLoading {
                    HStack {
                        Spacer()
                        ProgressView()
                            .padding()
                        Spacer()
                    }
                }
            } else if let error = policyViewModel.errorMessage {
                ErrorMessage(message: error)
            } else {
                Text("No policies available")
                    .foregroundColor(.gray)
                    .padding()
            }
        } header: {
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
    @Environment(\.colorScheme) var colorScheme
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
        .background(Color.white)
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .stroke(colorScheme == .dark ? Color.gray.opacity(0.5) : Color.clear, lineWidth: 2)
        }
        .background(colorScheme == .dark ? Color.clear : Color.white)
        .cornerRadius(16)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

