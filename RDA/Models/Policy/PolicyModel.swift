import Foundation

class PolicyModel: Identifiable{
    var id: UUID = UUID()
    var policy: String
    var icon: String
    var policyInfo: String
    var policyContent: [PolicyItem]
    init(policy: String, icon: String, policyInfo: String, policyContent: [PolicyItem]) {
        self.policy = policy
        self.icon = icon
        self.policyInfo = policyInfo
        self.policyContent = policyContent
    }
}

struct PolicyItem: Identifiable {
    var id: UUID = UUID()
    var icon: String?
    var policyContent: String?

    init(icon: String? = nil, policyContent: String? = nil) {
        self.icon = icon
        self.policyContent = policyContent
    }
}
