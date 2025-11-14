//
//  StaffAttendaceViewModel.swift
//  RDA
//
//  Created by sovanara  on 30/10/25.
//

import Foundation
import SwiftUI

@MainActor
class StaffAttendaceViewModel: ObservableObject {
    
    @Published var data: StaffAttendanceResponse?
    @Published var staffPayload: StaffPayload?
        
    @Published var selectedFilters: Set<AttendanceStatus> = []
    @Published var filteredAttendanceData: [StaffItem] = []
    @Published var errorMessage: String?
    @Published var isLoading = false
    
    @Published var selectedMonth: Int?
    @Published var selectedYear: Int?
    
    let filterOptions: [AttendanceStatus] = [.checkIn, .lateCheckIn, .permission, .missCheckIn]
    
    private let pageSize = 100
    private var currentPage = 1
    private var allFetchedData: [StaffItem] = []
    
    init() { }
    
    func fetchAttendance() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        
        do {
            let monthParam = buildMonthParameter()
            
            if selectedFilters.isEmpty {
                let response = try await AttendanceService.shared.getOwnStaffAttendance(
                    page: currentPage,
                    size: pageSize,
                    month: monthParam,
                    attendanceFilter: nil
                )
                
                data = response
                staffPayload = response.payload
                allFetchedData = response.payload?.items ?? []
                filteredAttendanceData = allFetchedData
                
                print("Fetched all staff attendance: \(filteredAttendanceData.count) items")
            } else {
                var combinedItems: [StaffItem] = []
                var seenIDs = Set<String>()
                
                print("Fetching staff data for \(selectedFilters.count) filters: \(selectedFilters.map { $0.text })")
                
                for filter in selectedFilters {
                    let filterParam = mapFilterToAPI(filter)
                    print("   → Fetching filter: \(filter.text) (API: \(filterParam))")
                    
                    let response = try await AttendanceService.shared.getOwnStaffAttendance(
                        page: 1,
                        size: pageSize,
                        month: monthParam,
                        attendanceFilter: filterParam
                    )
                    
                    let itemCount = response.payload?.items?.count ?? 0
                    print("   ✓ Got \(itemCount) items for \(filter.text)")
                    
                    if let items = response.payload?.items {
                        for item in items {
                            if let id = item.attendanceID, !seenIDs.contains(id) {
                                combinedItems.append(item)
                                seenIDs.insert(id)
                            }
                        }
                    }
                }
                
                combinedItems.sort { item1, item2 in
                    guard let date1 = item1.createAt, let date2 = item2.createAt else { return false }
                    return date1 > date2
                }
                
                allFetchedData = combinedItems
                filteredAttendanceData = combinedItems
                
                print("Combined result: \(filteredAttendanceData.count) unique items")
                if filteredAttendanceData.isEmpty {
                    print("No data found for any of the selected filters")
                }
            }
            
        } catch {
            errorMessage = error.localizedDescription
            filteredAttendanceData = []
            print("Error fetching staff attendance: \(error)")
        }
    }
    
    // Keep backward compatibility with existing code
    func ownStaffAttendance() async {
        await fetchAttendance()
    }
    
    func filterByMonth(_ month: Int) {
        selectedMonth = month
        if selectedYear == nil {
            selectedYear = Calendar.current.component(.year, from: Date())
        }
        currentPage = 1
        Task {
            await fetchAttendance()
        }
    }
    
    func filterByMonthAndYear(_ month: Int, year: Int) {
        selectedMonth = month
        selectedYear = year
        currentPage = 1
        Task {
            await fetchAttendance()
        }
    }
    
    func clearMonthFilter() {
        selectedMonth = nil
        selectedYear = nil
        currentPage = 1
        Task {
            await fetchAttendance()
        }
    }
    
    func toggleFilter(_ status: AttendanceStatus) {
        if selectedFilters.contains(status) {
            selectedFilters.remove(status)
        } else {
            selectedFilters.insert(status)
        }
        currentPage = 1
        Task {
            await fetchAttendance()
        }
    }
    
    func isFilterSelected(_ status: AttendanceStatus) -> Bool {
        return selectedFilters.contains(status)
    }
    
    private func buildMonthParameter() -> String? {
        guard let month = selectedMonth else { return nil }
        let year = selectedYear ?? Calendar.current.component(.year, from: Date())
        return String(format: "%d-%02d-01", year, month)
    }
    
    private func mapFilterToAPI(_ status: AttendanceStatus) -> String {
        switch status {
        case .checkIn:
            return "ON_TIME"
        case .lateCheckIn:
            return "LATE"
        case .permission:
            return "PERMISSION"
        case .missCheckIn:
            return "MISS_CHECK"
        default:
            return "ON_TIME"
        }
    }
    
    func cardInfo(for attendance: StaffItem) -> (
        checkInText: String,
        checkOutText: String,
        color: Color,
        checkInColor: Color,
        checkOutColor: Color?
    ) {
        print("Staff Card Info - CheckIn Status: '\(attendance.checkInStatus ?? "nil")', CheckOut Status: '\(attendance.checkOutStatus ?? "nil")'")
        
        let checkInStatus = AttendanceStatus(fromBackend: attendance.checkInStatus ?? "")
        let checkOutStatus = AttendanceStatus(fromBackend: attendance.checkOutStatus ?? "")
        
        let hasCheckOut = !(attendance.checkOutStatus?.isEmpty ?? true)
        
        let color: Color
        if checkInStatus == .missCheckIn || checkOutStatus == .missCheckOut {
            color = .error
        } else if checkInStatus == .lateCheckIn || checkOutStatus == .earlyCheckOut {
            color = .warning
        } else if checkInStatus == .permission || checkOutStatus == .permission {
            color = .gray
        } else {
            color = .prime
        }
        
        let checkInText = checkInStatus.text
        let checkOutText = hasCheckOut ? checkOutStatus.text : "-- --"
        let checkOutColor: Color? = hasCheckOut ? checkOutStatus.color : nil
        
        return (checkInText, checkOutText, color, checkInStatus.color, checkOutColor)
    }
}

extension StaffAttendaceViewModel {
    
    func formatDate(_ dateString: String) -> String {
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "yyyy-MM-dd"
        inputFormatter.locale = Locale(identifier: "en_US_POSIX")
        
        guard let date = inputFormatter.date(from: dateString) else {
            return dateString
        }
        
        let outputFormatter = DateFormatter()
        outputFormatter.dateFormat = "dd MMM yyyy"
        return outputFormatter.string(from: date)
    }
    
    func formatCheckInTime(_ timeString: String) -> String {
        if timeString == "00:00" {
            return "--:--"
        }
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        
        if let date = formatter.date(from: timeString) {
            let displayFormatter = DateFormatter()
            displayFormatter.dateFormat = "hh:mm a"
            return displayFormatter.string(from: date)
        }
        return timeString
    }
    
    func formatCheckOutTime(_ timeString: String) -> String {
        if timeString == "00:00" {
            return "--:--"
        }
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        
        if let date = formatter.date(from: timeString) {
            let displayFormatter = DateFormatter()
            displayFormatter.dateFormat = "hh:mm a"
            return displayFormatter.string(from: date)
        }
        return timeString
    }
}
