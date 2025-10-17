import Foundation
import SwiftUI

@MainActor
final class PolicyViewModel: ObservableObject {
    @Published var policy: String?
    @Published var icon: String?
    @Published var policyInfo: String?
    
    var mockPolicies: [PolicyModel] = [
        PolicyModel(
            policy: "Check-In/Check-Out Rules",
            icon: "clock.badge.checkmark",
            policyInfo: "Information of attendance policies",
            policyContent: [
                PolicyItem(icon: "clock.badge.exclamationmark", policyContent: "Students must check in before 8:01 AM. Late check-in after this time will be marked as late."),
                PolicyItem(icon: "door.left.hand.open", policyContent: "Check-out is only allowed after 5:00 PM for Monday-Friday. Early check-out requires permission."),
                PolicyItem(icon: "arrowshape.turn.up.left.2", policyContent: "If check-out occurs before 5:00 PM, it will be marked as early leave.")
            ]
        ),
        PolicyModel(
            policy: "Behavior Policy",
            icon: "person.text.rectangle",
            policyInfo: "Conduct and classroom behavior rules.",
            policyContent: [
                PolicyItem(icon: "hand.raised.slash.fill", policyContent: "Disrespect deducts 0.7 points."),
                PolicyItem(icon: "speaker.wave.3.fill", policyContent: "Disrupting class deducts 0.4 points."),
                PolicyItem(icon: "person.2.wave.2.fill", policyContent: "Bullying results in suspension."),
                PolicyItem(icon: "exclamationmark.triangle.fill", policyContent: "Failure to comply results in a warning."),
                PolicyItem(icon: "xmark.octagon.fill", policyContent: "Fighting results in expulsion.")
            ]
        ),
        PolicyModel(
            policy: "Leave Request Guideline",
            icon: "calendar.badge.clock",
            policyInfo: "Guidelines for submitting leave requests.",
            policyContent: [
                PolicyItem(icon: "calendar.badge.plus", policyContent: "Planned absences require 48-hour advance notice via student portal."),
                PolicyItem(icon: "stethoscope", policyContent: "Medical appointments require documentation."),
                PolicyItem(icon: "doc.badge.clock", policyContent: "Project deadlines may be extended for documented absences.")
            ]
        ),
        PolicyModel(
            policy: "Overtime & Go Out-Side",
            icon: "figure.walk.motion",
            policyInfo: "Guidelines for overtime study and outdoor permission.",
            policyContent: [
                PolicyItem(icon: "book.closed.fill", policyContent: "Weekday: Extra research classes are from 6:00 PM to 8:30 PM."),
                PolicyItem(icon: "tshirt.fill", policyContent: "No hats indoors."),
                PolicyItem(icon: "scissors", policyContent: "No extreme hairstyles allowed."),
                PolicyItem(icon: "eyeglasses", policyContent: "No sunglasses indoors."),
                PolicyItem(icon: "paintbrush.fill", policyContent: "No makeup in class.")
            ]
        ),
        PolicyModel(
            policy: "Attendance Consequences & Warning",
            icon: "exclamationmark.circle.fill",
            policyInfo: "Consequences related to attendance and warnings.",
            policyContent: [
                PolicyItem(icon: "clock.badge.minus", policyContent: "Being late will deduct 0.75 points."),
                PolicyItem(icon: "bed.double.fill", policyContent: "Taking leave will deduct 1 point."),
                PolicyItem(icon: "arrow.uturn.backward.circle.fill", policyContent: "Leaving early or going outside under 2 hours deducts 0.5 points; over 2 hours deducts 1 point."),
                PolicyItem(icon: "bell.badge", policyContent: "Warning in 1/3 subjects in the same month reduces allowance by 50%."),
                PolicyItem(icon: "bell.badge.fill", policyContent: "Warning in 2/3 subjects in the same month reduces allowance by 100%."),
                PolicyItem(icon: "graduationcap.fill", policyContent: "Warning in 3/3 subjects in the same month results in loss of scholarship.")
            ]
        )
    ]
}
