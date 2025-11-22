import Foundation

@MainActor
class GenerationViewModel: ObservableObject{
    @Published var response: GenerationModel?
    @Published var createRuleResponse: CreateRuleResponse?
    
    @Published var policyTitle: String = ""
    @Published var policySubTitle: String?
    @Published var policyRule: [PolicyItem]?
    
    @Published var errorMessage: String?
    @Published var isLoading: Bool = false
    private var loadTask: Task<Void, Never>?
    
    func createRule(ruleFor: String, genId: String) async{
        let rulePolicyItems = RuleModelPolicyItem(icon: "icon", content: "content")
        let ruleInfor = RuleModelRuleInfo(icon: "icon", policyItems: [rulePolicyItems], policyTitle: "", policyDescription: "Des")
        
        
        let ruleRequest = RuleRequest(generationID: genId, ruleInfo: ruleInfor, ruleType: "")
        do{
            let response = try await
            RuleService.shared.createRule(ruleRequest: ruleRequest)
            if response.status == "OK"{
                createRuleResponse = response
            }
            isLoading = false
        }catch{
            isLoading = false
            errorMessage = error.localizedDescription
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
