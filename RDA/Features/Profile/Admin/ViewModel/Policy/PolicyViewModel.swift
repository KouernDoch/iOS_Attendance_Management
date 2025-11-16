import Foundation
import SwiftUI

@MainActor
final class PolicyViewModel: ObservableObject {
    @Published var policy: String?
    @Published var icon: String?
    @Published var policyInfo: String?
    
    @Published var ruleModel: RuleModel?
    @Published var ruleModelPayload: RuleModelPayload?
    
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    func getAllRule() async{
        isLoading = true
        do{
            let response = try await RuleService.shared.getAllRule()
            if response.status == "OK"{
                print("Get policy success")
                print("""
\(response.payload?.items)
""")
                ruleModel = response
                ruleModelPayload = response.payload
            }
        }catch{
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
    
    
    
    var mockPolicies: [PolicyModel] = [
        PolicyModel(
            policy: "Check-In/Check-Out Rules",
            icon: "check_in_out",
            policyInfo: "Information of attendance policies",
            policyContent: [
                PolicyItem(icon: "time", policyContent: "Students must check in before 8:01 AM. Late check-in after this time will be marked as late."),
                PolicyItem(icon: "check-in_wrong", policyContent: "Check-out is only allowed after 5:00 PM for Monday-Friday. Early check-out requires permission."),
                PolicyItem(icon: "check-incheck-out_before", policyContent: "If check-out occurs before 5:00 PM, it will be marked as early leave.")
            ]
        ),
        PolicyModel(
            policy: "Late Arrival Policy",
            icon: "late",
            policyInfo: "choose your each languages",
            policyContent: [
                PolicyItem(icon: "time", policyContent: "Disrespect deducts 0.7 points."),
                PolicyItem(icon: "speaker.wave.3.fill", policyContent: "Disrupting class deducts 0.4 points."),
                PolicyItem(icon: "check-in_wrong", policyContent: "Bullying results in suspension."),
                PolicyItem(icon: "exclamationmark.triangle.fill", policyContent: "Failure to comply results in a warning."),
                PolicyItem(icon: "check-incheck-out_before", policyContent: "Fighting results in expulsion.")
            ]
        ),
        PolicyModel(
            policy: "Leave Request Guideline",
            icon: "leave",
            policyInfo: "choose your each languages",
            policyContent: [
                PolicyItem(icon: "time", policyContent: "Planned absences require 48-hour advance notice via student portal."),
                PolicyItem(icon: "check-in_wrong", policyContent: "Medical appointments require documentation."),
                PolicyItem(icon: "check-incheck-out_before", policyContent: "Project deadlines may be extended for documented absences.")
            ]
        ),
        PolicyModel(
            policy: "Overtime & Go Out-Side",
            icon: "overtime",
            policyInfo: "choose your each languages",
            policyContent: [
                PolicyItem(icon: "time", policyContent: "Weekday: Extra research classes are from 6:00 PM to 8:30 PM."),
                PolicyItem(icon: "time", policyContent: "Weekend: The extra class research  8:00AM - 6:00PM"),
                PolicyItem(icon: "time", policyContent: "Student need to extra research more than 2h."),
                PolicyItem(icon: "check-incheck-out_before", policyContent: "Under 2 hours marked early leave can ask 6 times per month and 2 hours up marked go outside.")
            ]
        ),
        PolicyModel(
            policy: "Attendance Consequences & Warning",
            icon: "attendance_warning",
            policyInfo: "choose your each languages",
            policyContent: [
                PolicyItem(icon: "check-incheck-out_before", policyContent: "Being late will deduct 0.75 points."),
                PolicyItem(icon: "check-incheck-out_before", policyContent: "Taking leave will deduct 1 point."),
                PolicyItem(icon: "check-incheck-out_before", policyContent: "Leaving early or going outside under 2 hours deducts 0.5 points; over 2 hours deducts 1 point."),
                PolicyItem(icon: "check-incheck-out_before", policyContent: "Warning in 1/3 subjects in the same month reduces allowance by 50%."),
                PolicyItem(icon: "check-incheck-out_before", policyContent: "Warning in 2/3 subjects in the same month reduces allowance by 100%."),
                PolicyItem(icon: "check-incheck-out_before", policyContent: "Warning in 3/3 subjects in the same month results in loss of scholarship.")
            ]
        )
    ]
}
#Preview{
    ProfileStaffView().environmentObject(LanguageManager.shared)
}
import Foundation

// MARK: - Welcome
struct RuleModel: Codable {
    let message, status, requestedTime: String?
    let payload: RuleModelPayload?
}

// MARK: - Payload
struct RuleModelPayload: Codable {
    let items: [RuleModelItem]?
    let pagination: Pagination?
}

// MARK: - Item
struct RuleModelItem: Codable {
    let ruleID, ruleFor: String?
    let ruleInfo: RuleModelRuleInfo?
    let generation: Generation?
    let createdAt, updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case ruleID = "ruleId"
        case ruleFor, ruleInfo, generation, createdAt, updatedAt
    }
}

// MARK: - Generation
struct Generation: Codable {
    let generationID, generationName, startAt, endAt: String?
    let active: Bool?

    enum CodingKeys: String, CodingKey {
        case generationID = "generationId"
        case generationName, startAt, endAt, active
    }
}

// MARK: - RuleInfo
struct RuleModelRuleInfo: Codable {
    let policyItems: [RuleModelPolicyItem]?
    let policyTitle, policyDescription: String?
}

// MARK: - PolicyItem
struct RuleModelPolicyItem: Codable {
    let icon, content: String?
}

// MARK: - Pagination
struct RuleModelPagination: Codable {
    let totalElements, currentPage, pageSize, totalPages: Int?
}
