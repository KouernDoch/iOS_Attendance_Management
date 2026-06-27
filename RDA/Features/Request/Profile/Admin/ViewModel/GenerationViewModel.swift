import Foundation

@MainActor
class GenerationViewModel: ObservableObject{
    @Published var response: GenerationModel?
    @Published var createRuleResponse: CreateRuleResponse?
    
    @Published var policyTitle: String = ""
    @Published var policySubTitle: String = ""
    @Published var policyRule: [PolicyItem] = []
    
    // Store original values to detect changes
    private var originalPolicyTitle: String = ""
    private var originalPolicySubTitle: String = ""
    private var originalPolicyRule: [PolicyItem] = []
    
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
    
    func createRule(ruleFor: String, genId: String, ruleType: String, icon: String?, onSuccess: (() -> Void)? = nil) async{
        loadTask?.cancel()
        loadTask = Task {
            isLoading = true
            errorMessage = nil
            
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
                guard !Task.isCancelled else {
                    isLoading = false
                    return
                }
                
                let response = try await RuleService.shared.createRule(ruleRequest: ruleRequest, ruleFor: ruleFor)
                
                guard !Task.isCancelled else {
                    isLoading = false
                    return
                }
                
                if response.status == "CREATED" || response.status == "OK" {
                    createRuleResponse = response
                    NativeAlertManager.shared.showSuccess(
                        title: LanguageManager.shared.localizedString(forKey: "success"),
                        message: LanguageManager.shared.localizedString(forKey: "rule_created_successfully")
                    )
                    resetForm()
                    // Call success callback to dismiss
                    onSuccess?()
                } else {
                    errorMessage = response.message ?? LanguageManager.shared.localizedString(forKey: "failed_to_create_rule")
                    NativeAlertManager.shared.showError(
                        title: LanguageManager.shared.localizedString(forKey: "error"),
                        message: errorMessage ?? LanguageManager.shared.localizedString(forKey: "failed_to_create_rule")
                    )
                }
            }catch{
                guard !Task.isCancelled else {
                    isLoading = false
                    return
                }
                errorMessage = error.localizedDescription
                NativeAlertManager.shared.showError(
                    title: LanguageManager.shared.localizedString(forKey: "error"),
                    message: error.localizedDescription
                )
                print("Create Rule Error: \(error.localizedDescription)")
            }
            
            isLoading = false
        }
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
    
    func loadExistingRuleData(rule: RuleModelItem) {
        guard let ruleInfo = rule.ruleInfo else { return }
        
        // Populate form with existing rule data
        policyTitle = ruleInfo.policyTitle ?? ""
        policySubTitle = ruleInfo.policyDescription ?? ""
        
        // Convert RuleModelPolicyItem to PolicyItem
        policyRule = (ruleInfo.policyItems ?? []).map { item in
            PolicyItem(icon: item.icon, policyContent: item.content)
        }
        
        // Store original values for change detection
        originalPolicyTitle = policyTitle
        originalPolicySubTitle = policySubTitle
        originalPolicyRule = policyRule
    }
    
    // Check if the form has been modified from the original state
    func hasChanges() -> Bool {
        // Check if title changed
        if policyTitle != originalPolicyTitle {
            return true
        }
        
        // Check if subtitle changed
        if policySubTitle != originalPolicySubTitle {
            return true
        }
        
        // Check if policy rules changed (compare count and content)
        if policyRule.count != originalPolicyRule.count {
            return true
        }
        
        // Compare each policy item
        for (index, currentItem) in policyRule.enumerated() {
            if index >= originalPolicyRule.count {
                return true
            }
            let originalItem = originalPolicyRule[index]
            // Compare icon (handle nil values)
            let currentIcon = currentItem.icon ?? ""
            let originalIcon = originalItem.icon ?? ""
            if currentIcon != originalIcon {
                return true
            }
            // Compare content (handle nil values)
            let currentContent = currentItem.policyContent ?? ""
            let originalContent = originalItem.policyContent ?? ""
            if currentContent != originalContent {
                return true
            }
        }
        
        return false
    }
    
    func resetForm() {
        policyTitle = ""
        policySubTitle = ""
        policyRule = []
        errorMessage = nil
        originalPolicyTitle = ""
        originalPolicySubTitle = ""
        originalPolicyRule = []
    }
    
    func updateRule(ruleId: String, ruleFor: String, genId: String, ruleType: String, icon: String?, onSuccess: (() -> Void)? = nil) async {
        loadTask?.cancel()
        loadTask = Task {
            isLoading = true
            errorMessage = nil
            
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
            
            // For update, only send ruleInfo (as per API documentation)
            let updateRuleRequest = UpdateRuleRequest(ruleInfo: ruleInfor)
            
            // Debug: Print request details
            print("Update Rule Request:")
            print("  Rule ID: \(ruleId)")
            print("  Rule For: \(ruleFor)")
            print("  Generation ID: \(genId)")
            print("  Rule Type: \(ruleType)")
            
            do {
                guard !Task.isCancelled else {
                    isLoading = false
                    return
                }
                
                let updateURL = APIEndpoints.updateRule(ruleId: ruleId, ruleFor: ruleFor)
                print("Update URL: \(updateURL)")
                
                let response = try await RuleService.shared.updateRule(ruleId: ruleId, updateRuleRequest: updateRuleRequest, ruleFor: ruleFor)
                
                guard !Task.isCancelled else {
                    isLoading = false
                    return
                }
                
                if response.status == "OK" || response.status == "NO_CONTENT" {
                    NativeAlertManager.shared.showSuccess(
                        title: LanguageManager.shared.localizedString(forKey: "success"),
                        message: LanguageManager.shared.localizedString(forKey: "rule_updated_successfully")
                    )
                    resetForm()
                    // Call success callback to dismiss
                    onSuccess?()
                } else {
                    errorMessage = response.message ?? LanguageManager.shared.localizedString(forKey: "failed_to_update_rule")
                    NativeAlertManager.shared.showError(
                        title: LanguageManager.shared.localizedString(forKey: "error"),
                        message: errorMessage ?? LanguageManager.shared.localizedString(forKey: "failed_to_update_rule")
                    )
                }
            } catch {
                guard !Task.isCancelled else {
                    isLoading = false
                    return
                }
                errorMessage = error.localizedDescription
                NativeAlertManager.shared.showError(
                    title: LanguageManager.shared.localizedString(forKey: "error"),
                    message: error.localizedDescription
                )
                print("Update Rule Error: \(error.localizedDescription)")
            }
            
            isLoading = false
        }
    }
    
    func deleteRule(ruleId: String, onSuccess: (() -> Void)? = nil) async {
        loadTask?.cancel()
        loadTask = Task {
            isLoading = true
            errorMessage = nil
            
            do {
                guard !Task.isCancelled else {
                    isLoading = false
                    return
                }
                
                let response = try await RuleService.shared.deleteRule(ruleId: ruleId)
                
                guard !Task.isCancelled else {
                    isLoading = false
                    return
                }
                
                if response.status == "OK" || response.status == "NO_CONTENT" {
                    NativeAlertManager.shared.showSuccess(
                        title: LanguageManager.shared.localizedString(forKey: "success"),
                        message: LanguageManager.shared.localizedString(forKey: "rule_deleted_successfully")
                    )
                    resetForm()
                    // Call success callback
                    onSuccess?()
                } else {
                    errorMessage = response.message ?? LanguageManager.shared.localizedString(forKey: "failed_to_delete_rule")
                    NativeAlertManager.shared.showError(
                        title: LanguageManager.shared.localizedString(forKey: "error"),
                        message: errorMessage ?? LanguageManager.shared.localizedString(forKey: "failed_to_delete_rule")
                    )
                }
            } catch {
                guard !Task.isCancelled else {
                    isLoading = false
                    return
                }
                errorMessage = error.localizedDescription
                NativeAlertManager.shared.showError(
                    title: LanguageManager.shared.localizedString(forKey: "error"),
                    message: error.localizedDescription
                )
                print("Delete Rule Error: \(error.localizedDescription)")
            }
            
            isLoading = false
        }
    }
}


import Foundation
struct RuleRequest: Codable {
    let generationID: String
    let ruleInfo: RuleRequestInfo
    let ruleType: String
    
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

// MARK: - UpdateRuleRequest (only contains ruleInfo for updates)
struct UpdateRuleRequest: Codable {
    let ruleInfo: RuleRequestInfo
}
