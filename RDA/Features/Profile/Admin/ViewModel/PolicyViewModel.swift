import Foundation
import SwiftUI

@MainActor
final class PolicyViewModel: ObservableObject {
    @Published var policy: String?
    @Published var icon: String?
    @Published var policyInfo: String?
    
    @Published var ruleModel: RuleModel?
    @Published var ruleModelPayload: RuleModelPayload?
    @Published var ruleItems: [RuleModelItem] = []
    
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    var currentPage: Int = 1
        var totalPages: Int = 1

    var canLoadMore: Bool {
        return currentPage < totalPages && !isLoading
    }
    
    private var loadTask: Task<Void, Never>?
    
    func getAllRule(role: String) async {
            currentPage = 1
            ruleItems.removeAll()
            await loadRules(role: role, page: currentPage)
        }
        
        // Load more (for pagination)
        func loadMoreIfNeeded(role: String, currentItem item: RuleModelItem?) async {
            guard let item = item else { return }
            
            // Trigger load more when reaching near the end (last 2 items)
            let thresholdIndex = ruleItems.index(ruleItems.endIndex, offsetBy: -2)
            if ruleItems.firstIndex(where: { $0.ruleID == item.ruleID }) == thresholdIndex {
                await loadMore(role: role)
            }
        }
        
        // Load next page
        func loadMore(role: String) async {
            guard canLoadMore else { return }
            currentPage += 1
            await loadRules(role: role, page: currentPage)
        }
        
        // Core loading function
        private func loadRules(role: String, page: Int) async {
            loadTask?.cancel()
            loadTask = Task {
                isLoading = true
                errorMessage = nil
                
                do {
                    // Add 1 second delay for smooth transition (only for pagination, not initial load)
                    if page > 1 {
                        try await Task.sleep(nanoseconds: 1_000_000_000) // 1 second
                        guard !Task.isCancelled else { return }
                    }
                    
                    let response = try await RuleService.shared.getAllRule(role: role, page: page)
                    guard !Task.isCancelled else { return }
                    
                    // Update pagination info
                    totalPages = response.payload?.pagination?.totalPages ?? 1
                    
                    // Append new items to existing array
                    if let newItems = response.payload?.items {
                        ruleItems.append(contentsOf: newItems)
                    }
                    
                    if response.status == "OK" {
                        ruleModel = response
                        ruleModelPayload = response.payload
                    }
                } catch {
                    guard !Task.isCancelled else { return }
                    print("Policy Error: \(error.localizedDescription)")
                    errorMessage = error.localizedDescription
                }
                
                isLoading = false
            }
        }
        
        // Optional: Reset pagination
        func reset() {
            currentPage = 1
            totalPages = 1
            ruleItems.removeAll()
            errorMessage = nil
        }
    
//    func getAllRule(role: String) async{
//        loadTask?.cancel()
//        loadTask = Task{
//            isLoading = true
//            errorMessage = nil
//            do{
//                let response = try await RuleService.shared.getAllRule(role: role)
//                guard !Task.isCancelled else{ return }
//                if response.status == "OK"{
//                    ruleModel = response
//                    ruleModelPayload = response.payload
//                }
//            }catch{
//                guard !Task.isCancelled else { return }
//                print("Policy Error: \(error.localizedDescription)")
//                errorMessage = error.localizedDescription
//            }
//            isLoading = false
//        }
//    }
//    
    
    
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

struct RuleModel: Codable {
    let message, status, requestedTime: String?
    let payload: RuleModelPayload?
}

struct RuleModelPayload: Codable {
    let items: [RuleModelItem]?
    let pagination: RuleModelPagination?
}

struct RuleModelItem: Codable {
    let ruleID: String?
    let ruleType: String?
    let ruleFor: String?
    let generationName: String?
    let ruleInfo: RuleModelRuleInfo?
    let createdAt, updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case ruleID = "ruleId"
        case ruleType, ruleFor, generationName, ruleInfo, createdAt, updatedAt
    }
}

struct RuleModelRuleInfo: Codable {
    let icon: String?
    let policyItems: [RuleModelPolicyItem]?
    let policyTitle, policyDescription: String?
}

struct RuleModelPolicyItem: Codable {
    let icon, content: String?
}

struct RuleModelPagination: Codable {
    let totalElements, currentPage, pageSize, totalPages: Int?
}
