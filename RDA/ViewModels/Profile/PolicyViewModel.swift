//
//  AuthViewModel.swift
//  RDA
//
//  Created by Apple on 10/16/25.
//

import Foundation
import SwiftUI

@MainActor
final class PolicyViewModel: ObservableObject {
    @Published var policy: String?
    @Published var icon: String?
    @Published var policyInfo: String?
    
    var mockPolicies: [PolicyModel] = [
        PolicyModel(
            policy: "Attendance Policy",
            icon: "doc.text",
            policyInfo: "Rules and consequences for attendance.",
            policyContent: [
                PolicyItem(icon: "clock.fill", policyContent: "Arriving late deducts 0.5 points."),
                PolicyItem(icon: "calendar.badge.minus", policyContent: "Unexcused absence deducts 1 point."),
                PolicyItem(icon: "arrow.uturn.left", policyContent: "Leaving early deducts 0.25 points."),
                PolicyItem(icon: "bell.slash", policyContent: "Missed roll call deducts 0.3 points."),
                PolicyItem(icon: "exclamationmark.triangle", policyContent: "Three warnings: suspension.")
            ]
        ),
        PolicyModel(
            policy: "Behavior Policy",
            icon: "person.crop.circle.badge.exclamationmark",
            policyInfo: "Conduct and classroom behavior rules.",
            policyContent: [
                PolicyItem(icon: "hand.raised.fill", policyContent: "Disrespect deducts 0.7 points."),
                PolicyItem(icon: "megaphone.fill", policyContent: "Disrupting class deducts 0.4 points."),
                PolicyItem(icon: "person.2.fill", policyContent: "Bullying results in suspension."),
                PolicyItem(icon: "questionmark.circle", policyContent: "Failure to comply warns student."),
                PolicyItem(icon: "xmark.octagon", policyContent: "Fighting results in expulsion.")
            ]
        ),
        PolicyModel(
            policy: "Exam Policy",
            icon: "pencil.and.outline",
            policyInfo: "Exam rules & integrity measures.",
            policyContent: [
                PolicyItem(icon: "eye.slash", policyContent: "Cheating voids exam."),
                PolicyItem(icon: "doc.plaintext", policyContent: "Missing exam: 0 unless excused."),
                PolicyItem(icon: "staroflife", policyContent: "Medical absences need doctor’s note."),
                PolicyItem(icon: "exclamationmark.bubble", policyContent: "Talking during exam warns student."),
                PolicyItem(icon: "pencil.tip", policyContent: "Bring your own materials.")
            ]
        ),
        PolicyModel(
            policy: "Dress Code Policy",
            icon: "tshirt.fill",
            policyInfo: "Required attire for all students.",
            policyContent: [
                PolicyItem(icon: "tshirt", policyContent: "Uniform required on Mondays."),
                PolicyItem(icon: "sun.max", policyContent: "No hats indoors."),
                PolicyItem(icon: "scissors", policyContent: "No extreme hairstyles allowed."),
                PolicyItem(icon: "eyeglasses", policyContent: "No sunglasses indoors."),
                PolicyItem(icon: "paintbrush", policyContent: "No makeup in class.")
            ]
        ),
        PolicyModel(
            policy: "Digital Devices Policy",
            icon: "iphone.gen3",
            policyInfo: "Rules for device usage at school.",
            policyContent: [
                PolicyItem(icon: "iphone.slash", policyContent: "Phone use forbidden during class."),
                PolicyItem(icon: "headphones", policyContent: "No headphones unless allowed."),
                PolicyItem(icon: "camera", policyContent: "No photos in class without permission."),
                PolicyItem(icon: "gamecontroller", policyContent: "No games during lessons."),
                PolicyItem(icon: "wifi.exclamationmark", policyContent: "No hotspot sharing on campus.")
            ]
        )
    ]
}
