//
//  AttendanceViewModel.swift
//  RDA
//
//  Created by sovanara  on 15/10/25.
//

import Foundation
import SwiftUI

@MainActor
class AdminAttendanceViewModel: ObservableObject {
    
    @Published var data: AdminAttendanceResponse?
    @Published var adminPayload: AdminPayload?
    @Published var errorMessage: String?
    @Published var searchText: String = ""
    @Published var selectedMonth: String?
    
    // Filtering state
    @Published var selectedFilters: Set<AttendanceStatus> = []
    @Published var filteredAttendanceData: [AdminAttendanceItem] = []
    
    init() {}
    
    func allAttendance() async {
        do {
            let response = try await AttendanceService.shared.getAllAttendance()
            data = response
            adminPayload = response.payload
            applyLocalFilters()
            print("All attendance loaded successfully")
        } catch {
            errorMessage = error.localizedDescription
            print("Fetch error:", error.localizedDescription)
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
        
        selectedMonth = String(format: "%04d-%02d", currentYear, month)
        
        do {
            let response = try await AttendanceService.shared.getAllAttendance(
                fromDate: firstDay.toDateString(),
                toDate: lastDay.toDateString()
            )
            data = response
            adminPayload = response.payload
            applyLocalFilters()
            print("Filtered by month: \(month) (\(selectedMonth ?? ""))")
        } catch {
            errorMessage = error.localizedDescription
            print("Month filter error:", error.localizedDescription)
        }
    }
    
    func applyFilters(
        role: String?,
        classId: String?,
        attendanceStatus: String?,
        fromDate: String?,
        toDate: String?
    ) async {
        do {
            let response = try await AttendanceService.shared.getAllAttendance(
                role: role,
                classId: classId,
                attendanceStatus: attendanceStatus,
                fromDate: fromDate,
                toDate: toDate
            )
            data = response
            adminPayload = response.payload
            applyLocalFilters()
        } catch {
            errorMessage = error.localizedDescription
            print("Apply filters error:", error.localizedDescription)
        }
    }
    
    func updateSearchText(_ text: String) {
        searchText = text
        applyLocalFilters()
    }
    
    private func applyLocalFilters() {
        guard let items = adminPayload?.items else {
            filteredAttendanceData = []
            return
        }
        
        var filtered = items
        
        if !searchText.isEmpty {
            let query = searchText.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
            filtered = filtered.filter { item in
                (item.attendanceUserDTO?.userName?.lowercased().contains(query) ?? false) ||
                (item.attendanceUserDTO?.info?.lowercased().contains(query) ?? false)
            }
        }
        
        filteredAttendanceData = filtered
    }
    
    func isStaffUser(_ item: AdminAttendanceItem) -> Bool {
        guard let info = item.attendanceUserDTO?.info else { return false }
        let staffKeywords = ["Instructor", "Department", "Admin", "HR", "IT", "Manager", "Director"]
        return staffKeywords.contains(where: { info.contains($0) })
    }
    
    func isStudentUser(_ item: AdminAttendanceItem) -> Bool {
        guard let info = item.attendanceUserDTO?.info else { return false }
        // Students typically have class info
        let studentKeywords = ["Class", "Student"]
        return studentKeywords.contains(where: { info.contains($0) })
    }
    
    func updateCheckInTime(for attendanceId: String, to time: String) {
        guard var response = data,
              var payload = response.payload,
              var items = payload.items else {
            return
        }
        
        if let index = items.firstIndex(where: { $0.attendanceID == attendanceId }) {
            var updatedItem = items[index]
            updatedItem.checkIn = time
            items[index] = updatedItem
            
            payload.items = items
            response.payload = payload
            data = response
            adminPayload = payload
            applyLocalFilters()
        }
    }

    func updateCheckOutTime(for attendanceId: String, to time: String) {
        guard var response = data,
              var payload = response.payload,
              var items = payload.items else {
            return
        }
        
        if let index = items.firstIndex(where: { $0.attendanceID == attendanceId }) {
            var updatedItem = items[index]
            updatedItem.checkOut = time
            items[index] = updatedItem

            payload.items = items
            response.payload = payload
            data = response
            adminPayload = payload
            applyLocalFilters()
        }
    }
}

extension AdminAttendanceViewModel {
    

    func formatDateSlash(_ dateString: String) -> String {
        let inputFormatter = DateFormatter()
        inputFormatter.locale = Locale(identifier: "en_US_POSIX")
        inputFormatter.dateFormat = "dd MMMM yyyy"   // 👈 Change this to match your API format
        
        let outputFormatter = DateFormatter()
        outputFormatter.dateFormat = "dd/MM/yyyy"  // 👈 Result format
        
        if let date = inputFormatter.date(from: dateString) {
            return outputFormatter.string(from: date)
        } else {
            return dateString // fallback if API date is already clean
        }
    }

    
    func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMM yyyy"
        return formatter.string(from: date)
    }
}
