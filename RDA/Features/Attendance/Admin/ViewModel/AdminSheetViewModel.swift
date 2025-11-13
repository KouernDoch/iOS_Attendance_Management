//
//  AdminSheetViewModel.swift
//  RDA
//
//  Created by sovanara  on 27/10/25.
//

import Foundation
import SwiftUI
import Combine


@MainActor
class AdminSheetViewModel : ObservableObject {
    @Published var selectFilterDateLeft: Date? = nil
    @Published var selectFilterDateRight: Date? = nil
    @Published var showPickerLeft = false
    @Published var showPickerRight = false
    @Published var showMenu = false
    @Published var selectMenu = ""
    @Published var selectedClass = ""
    @Published var selectedInstructor = ""
    @Published var selectedStatus = ""
    @Published var dateLeftValidationState : ValidationState = .valid
    @Published var dateRightValidationState : ValidationState = .valid
    
    @Published var data : AdminAttendanceResponse?
    @Published var adminPayload: AdminPayload?

    
    
    @Published var errorMessage : String?
    
    private var cancelables = Set<AnyCancellable>()
    init() {
        $selectFilterDateLeft
                    .map { startDate -> ValidationState in
                        guard let startDate else {
                            return .invalid(message: "Please select a start date")
                        }
                        if Calendar.current.isDateInToday(startDate) {
                            return .valid
                        }
                        if startDate > Date() {
                            return .invalid(message: "Start date cannot be in the future")
                        }
                        return .valid
                    }
                    .assign(to: &$dateLeftValidationState)
    }
    
    
    
    func filterByRole(role : String) async {
        do {
            let response = try await AttendanceService.shared.getRoleFilterAttendance(role: role)
            print("Data Nov Nis :", response)
            data = response
            adminPayload = response.payload
        } catch {
            errorMessage = error.localizedDescription
            print("Fetch min ban te :", error.localizedDescription)
        }
    }

    
    
    func minEndDate() -> Date {
        guard let start = selectFilterDateLeft else {
            return Date()
        }
        return Calendar.current.date(byAdding: .day, value: 1, to: start) ?? start
    }
    
    func startDateIsToday() -> Bool {
        guard let start = selectFilterDateLeft else {
            return false
        }
        return Calendar.current.isDateInToday(start)
    }
    
    func handleAutoEndDateSelection(newStartDate: Date) {
        let calendar = Calendar.current
        let yesterday = calendar.date(byAdding: .day, value: -1, to: Date())!

        if calendar.isDate(newStartDate, inSameDayAs: yesterday) {
            selectFilterDateRight = Date()
        } else {
            selectFilterDateRight = nil
        }
    }
    
    
}
