//
//  AdminSheetViewModel.swift
//  RDA
//
//  Created by sovanara  on 27/10/25.
//

import Foundation
import SwiftUI
import Combine

enum SelectFilterRole {
    case staff, student
}

enum ValidationState {
    case valid, invalid(message: String)
}

@MainActor
class AdminSheetViewModel: ObservableObject {
    @Published var selectFilterDateLeft: Date? = nil
    @Published var selectFilterDateRight: Date? = nil
    @Published var showPickerLeft = false
    @Published var showPickerRight = false
    @Published var showMenu = false
    @Published var selectMenu = ""
    @Published var selectedClass = ""
    @Published var selectedClassId: String? = nil
    @Published var selectedInstructor = ""
    @Published var selectedStatus = ""
    @Published var selectedRole: SelectFilterRole? = nil
    @Published var dateLeftValidationState: ValidationState = .valid
    @Published var dateRightValidationState: ValidationState = .valid
    
    @Published var data: AdminAttendanceResponse?
    @Published var adminPayload: AdminPayload?
    @Published var errorMessage: String?
    
    @Published var classes: [ClassItem] = []
    @Published var isLoadingClasses: Bool = false
    @Published var classesError: String?
    
    let departments: [DepartmentItem] = [
        DepartmentItem(id: "it-instructor-id", name: "IT Instructor")
    ]
    
    private var cancelables = Set<AnyCancellable>()
    private var hasLoadedClasses = false
    
    init() {
        $selectFilterDateLeft
            .map { startDate -> ValidationState in
                guard let startDate else {
                    return .valid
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
        
        Task {
            await loadClasses()
        }
    }
    
    func loadClasses() async {
        guard !hasLoadedClasses else { return }
        hasLoadedClasses = true
        
        isLoadingClasses = true
        classesError = nil
        
        do {
            let response = try await AttendanceService.shared.getAllClasses()
            classes = response.payload.map { payload in
                ClassItem(id: payload.classID, name: payload.className)
            }
            isLoadingClasses = false
        } catch {
            classesError = error.localizedDescription
            isLoadingClasses = false
            print("Error loading classes: \(error.localizedDescription)")
            classes = []
        }
    }
    
    func applyFilters() async {
        let role = selectedRole == .student ? "STUDENT" : selectedRole == .staff ? "STAFF" : nil
        let classId = selectedRole == .student ? selectedClassId : nil
        let attendanceStatus = convertStatusToBackend(selectedStatus)
        
        let fromDate = selectFilterDateLeft?.toDateString()
        let toDate = selectFilterDateRight?.toDateString()
        
        do {
            let response = try await AttendanceService.shared.getAllAttendance(
                role: role,
                classId: classId,
                attendanceStatus: attendanceStatus,
                fromDate: fromDate,
                toDate: toDate,
                date: nil,
                name: nil
            )
            data = response
            adminPayload = response.payload
        } catch {
            errorMessage = error.localizedDescription
            print("Filter error:", error.localizedDescription)
        }
    }
    
    func filterByMonth(_ month: Int) async {
        let calendar = Calendar.current
        let currentYear = calendar.component(.year, from: Date())
        
        var startComponents = DateComponents()
        startComponents.year = currentYear
        startComponents.month = month
        startComponents.day = 1
        
        guard let firstDay = calendar.date(from: startComponents) else { return }
        
        let range = calendar.range(of: .day, in: .month, for: firstDay)
        let lastDay = calendar.date(byAdding: DateComponents(day: (range?.count ?? 1) - 1), to: firstDay)!
        
        do {
            let response = try await AttendanceService.shared.getAllAttendance(
                role: nil,
                classId: nil,
                attendanceStatus: nil,
                fromDate: firstDay.toDateString(),
                toDate: lastDay.toDateString(),
                date: nil,
                name: nil
            )
            data = response
            adminPayload = response.payload
            print("Filtered by month: \(month)")
        } catch {
            errorMessage = error.localizedDescription
            print("Month filter error:", error.localizedDescription)
        }
    }
    
    private func convertStatusToBackend(_ status: String) -> String? {
        switch status {
        case "On Time": return "ON_TIME"
        case "Late": return "LATE"
        case "Permission": return "PERMISSION"
        case "Miss Check": return "MISS_SCAN"
        default: return nil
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
    
    func resetAll() {
        selectedRole = nil
        selectMenu = ""
        selectedClass = ""
        selectedClassId = nil
        selectedInstructor = ""
        selectedStatus = ""
        selectFilterDateLeft = nil
        selectFilterDateRight = nil
        showPickerLeft = false
        showPickerRight = false
    }
}

extension Date {
    func toDateString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: self)
    }
}
