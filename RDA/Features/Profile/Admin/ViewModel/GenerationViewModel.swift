import Foundation

@MainActor
class GenerationViewModel: ObservableObject{
    @Published var response: GenerationModel?
    @Published var createRuleResponse: CreateRuleResponse?
    
    @Published var policyTitle: String = ""
    @Published var policySubTitle: String = ""
    @Published var policyRule: [PolicyItem] = []
    
    
    @Published var errorMessage: String?
    @Published var isLoading: Bool = false
    private var loadTask: Task<Void, Never>?
    
    func addPolicyItem(icon: String, content: String) {
        let newItem = PolicyItem(icon: icon, policyContent: content)
        policyRule.append(newItem)
    }

    func removePolicyItem(at index: Int) {
        guard index < policyRule.count else { return }
        policyRule.remove(at: index)
    }
    
    func createRule(ruleFor: String, genId: String, ruleType: String, icon: String?) async{
        let ruleRequestPolicyItems = policyRule.map { policyItem in
            RuleRequestPolicyItem(
                icon: policyItem.icon ?? "time",
                content: policyItem.policyContent ?? ""
            )
        }
        let ruleInfor = RuleRequestInfo(
            icon: icon ?? "",
            policyItems: ruleRequestPolicyItems,
            policyTitle: policyTitle,
            policyDescription: policySubTitle
        )
        
        let ruleRequest = RuleRequest(
            generationID: genId,
            ruleInfo: ruleInfor,
            ruleType: ruleType
        )
        do{
            let response = try await
            RuleService.shared.createRule(ruleRequest: ruleRequest, ruleFor: ruleFor)
            if response.status == "CREATED"{
                createRuleResponse = response
                NativeAlertManager.shared.showSuccess(title: "Success", message: "Create rule succes")
            }
            isLoading = false
        }catch{
            isLoading = false
            errorMessage = error.localizedDescription
            NativeAlertManager.shared.showError(title: "Error", message: error.localizedDescription)
            print("\(error.localizedDescription)")
        }
        isLoading = false
    }
    
    func loadGenerations() async {
        loadTask?.cancel()
        loadTask = Task {
            isLoading = true
            do {
                let result = try await GenerationService.shared.getAllGeneration()
                guard !Task.isCancelled else {
                    isLoading = false
                    return
                }
                if result.status == "OK" {
                    response = result
                } else {
                    errorMessage = "Unexpected status: \(result.status)"
                }
            } catch {
                guard !Task.isCancelled else {
                    isLoading = false
                    return
                }
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }
}


import Foundation
struct RuleRequest: Codable {
    let generationID: String  // Remove Optional
    let ruleInfo: RuleRequestInfo  // Remove Optional
    let ruleType: String  // Remove Optional
    
    enum CodingKeys: String, CodingKey {
        case generationID = "generationId"
        case ruleInfo
        case ruleType
    }
}

struct RuleRequestInfo: Codable {
    let icon: String
    let policyItems: [RuleRequestPolicyItem]
    let policyTitle: String
    let policyDescription: String
}

struct RuleRequestPolicyItem: Codable {
    let icon: String
    let content: String
}
