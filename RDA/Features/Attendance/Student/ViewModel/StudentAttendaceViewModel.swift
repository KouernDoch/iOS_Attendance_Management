import Foundation
import SwiftUI

@MainActor
class StudentAttendanceViewModel: ObservableObject {
    
    @Published var data: StudentAttendanceResponse?
    @Published var studentPayload: StudentPayload?
    
    @Published var selectedFilters: Set<AttendanceStatus> = []
    @Published var filteredAttendanceData: [StudentItem] = []
    @Published var errorMessage: String?
    
    private var allAttendanceData: [StudentItem] = []
    @Published var selectedMonth: Int?
    @Published var selectedYear: Int?
    
    let filterOptions: [AttendanceStatus] = [.checkIn, .lateCheckIn, .permission, .missCheckIn]
    
    init() { }
    
    func ownAttendance() async {
        do {
            let response = try await AttendanceService.shared.getOwnAttendance()
            data = response
            studentPayload = response.payload
            allAttendanceData = response.payload?.items ?? []
            applyFilters()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func filterByMonth(_ month: Int) {
        selectedMonth = month
        if selectedYear == nil {
            selectedYear = Calendar.current.component(.year, from: Date())
        }
        applyFilters()
    }
    
    func filterByMonthAndYear(_ month: Int, year: Int) {
        selectedMonth = month
        selectedYear = year
        applyFilters()
    }
    
    func clearMonthFilter() {
        selectedMonth = nil
        selectedYear = nil
        applyFilters()
    }
    
    func toggleFilter(_ status: AttendanceStatus) {
        if selectedFilters.contains(status) {
            selectedFilters.remove(status)
        } else {
            selectedFilters.insert(status)
        }
        Task {
            print("laod filter attendence")
            await loadFilteredAttendance()
        }
    }
    
    private func loadFilteredAttendance() async {
        if selectedFilters.isEmpty {
            await ownAttendance()
            return
        }
    
    guard let firstFilter = selectedFilters.first else {
            await ownAttendance()
            
            return
        }
        
        do {
            let response: StudentAttendanceResponse
            
            switch firstFilter {
            case .checkIn:
                response = try await AttendanceService.shared.onTimeFilterAttendance()
            case .lateCheckIn:
                response = try await AttendanceService.shared.lateFilterAttendance()
            case .permission:
                response = try await AttendanceService.shared.permissionAttendance()
            case .missCheckIn:
                response = try await AttendanceService.shared.missCheckFilterAttendance()
            case .earlyCheckOut:
                response = try await AttendanceService.shared.earlyLeaveFilterAttendance()
            default:
                response = try await AttendanceService.shared.getOwnAttendance()
            }
            
            data = response
            studentPayload = response.payload
            allAttendanceData = response.payload?.items ?? []
            
            // Apply local filters if multiple filters are selected
            applyFilters()
            
            print("==========>>", allAttendanceData)
        } catch {
            errorMessage = error.localizedDescription
            print("Error hai Fetch dol na tt")
        }
    }
    
    func isFilterSelected(_ status: AttendanceStatus) -> Bool {
        return selectedFilters.contains(status)
    }
    
    func applyFilters() {
        var items = allAttendanceData
        
        if let selectedMonth = selectedMonth {
            let year = selectedYear ?? Calendar.current.component(.year, from: Date())
            items = items.filter { item in
                guard let dateString = item.createAt else { return false }
                return isInMonthAndYear(dateString: dateString, month: selectedMonth, year: year)
            }
        }
        
        if !selectedFilters.isEmpty {
            items = items.filter { item in
                selectedFilters.contains { filter in
                    matchesFilter(item: item, filter: filter)
                }
            }
        }
        
        filteredAttendanceData = items
        print("mer ey kmean data re")
    }
    
    private func isInMonthAndYear(dateString: String, month: Int, year: Int) -> Bool {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        
        guard let itemDate = formatter.date(from: dateString) else {
            return false
        }
        
        let calendar = Calendar.current
        let itemMonth = calendar.component(.month, from: itemDate)
        let itemYear = calendar.component(.year, from: itemDate)
        
        return itemMonth == month && itemYear == year
    }
    
    private func matchesFilter(item: StudentItem, filter: AttendanceStatus) -> Bool {
        let checkInStatus = AttendanceStatus(fromBackend: item.checkInStatus ?? "")
        let checkOutStatus = AttendanceStatus(fromBackend: item.checkOutStatus ?? "")
        
        switch filter {
        case .checkIn:
            return checkInStatus == .checkIn
            
        case .lateCheckIn:
            return checkInStatus == .lateCheckIn || checkOutStatus == .earlyCheckOut
            
        case .permission:
            return checkInStatus == .permission || checkOutStatus == .permission
            
        case .missCheckIn:
            return checkInStatus == .missCheckIn || checkOutStatus == .missCheckOut
            
        default:
            return false
        }
    }
    
    func cardInfo(for attendance: StudentItem) -> (
        checkInText: String,
        checkOutText: String,
        color: Color,
        checkInColor: Color,
        checkOutColor: Color?
    ) {
        let checkInStatus = AttendanceStatus(fromBackend: attendance.checkInStatus ?? "")
        let checkOutStatus = AttendanceStatus(fromBackend: attendance.checkOutStatus ?? "")
        
        let hasCheckOut = attendance.checkOutStatus?.isEmpty == false
        let color = hasCheckOut ? determineOverallColor(checkIn: checkInStatus, checkOut: checkOutStatus) : checkInStatus.color
        
        let checkInText = checkInStatus.text
        let checkOutText = hasCheckOut ? checkOutStatus.text : "--"
        let checkOutColor: Color? = hasCheckOut ? checkOutStatus.color : nil
        
        return (checkInText, checkOutText, color, checkInStatus.color, checkOutColor)
    }
    
    private func determineOverallColor(checkIn: AttendanceStatus, checkOut: AttendanceStatus) -> Color {
        let statuses = [checkIn, checkOut]
        
        if statuses.contains(where: { $0 == .missCheckIn || $0 == .missCheckOut }) {
            return .error
        } else if statuses.contains(where: { $0 == .lateCheckIn || $0 == .earlyCheckOut }) {
            return .warning
        } else if statuses.contains(.permission) {
            return .gray
        } else {
            return .prime
        }
    }
}

extension StudentAttendanceViewModel {
    
    func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMM yyyy"
        return formatter.string(from: date)
    }
    
    func formatCheckInTime(_ timeString: String) -> String {
        if timeString == "00:00" {
            return "00:00 AM"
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
            return "00:00 PM"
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
