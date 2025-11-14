import Foundation
import SwiftUI

@MainActor
class StudentAttendanceViewModel: ObservableObject {
    
    @Published var data: StudentAttendanceResponse?
    @Published var studentPayload: StudentPayload?
    
    @Published var selectedFilters: Set<AttendanceStatus> = []
    @Published var filteredAttendanceData: [StudentItem] = []
    @Published var errorMessage: String?
    @Published var isLoading = false
    
    @Published var selectedMonth: Int?
    @Published var selectedYear: Int?
    
    private var loadTask: Task<Void, Never>?
    
    let filterOptions: [AttendanceStatus] = [.checkIn, .lateCheckIn, .permission, .missCheckIn]
    
    private let pageSize = 10
    private var currentPage = 1
    private var allFetchedData: [StudentItem] = []
    
    init() { }
    
    func fetchAttendance() async {
        loadTask?.cancel()
        loadTask = Task {
            isLoading = true
            errorMessage = nil
            do {
                let monthParam = buildMonthParameter()
                
                if selectedFilters.isEmpty {
                    let response = try await AttendanceService.shared.getOwnAttendance(
                        page: currentPage,
                        size: pageSize,
                        month: monthParam,
                        attendanceFilter: nil
                    )
                    
                    data = response
                    studentPayload = response.payload
                    allFetchedData = response.payload?.items ?? []
                    filteredAttendanceData = allFetchedData
                    
                    print("Fetched all attendance: \(filteredAttendanceData.count) items")
                } else {
                    // Fetch data for each selected filter and combine
                    var combinedItems: [StudentItem] = []
                    var seenIDs = Set<String>()
                    
                    for filter in selectedFilters {
                        let filterParam = mapFilterToAPI(filter)
                        let response = try await AttendanceService.shared.getOwnAttendance(
                            page: 1,
                            size: pageSize,
                            month: monthParam,
                            attendanceFilter: filterParam
                        )
                        
                        if let items = response.payload?.items {
                            for item in items {
                                if let id = item.attendanceID, !seenIDs.contains(id) {
                                    combinedItems.append(item)
                                    seenIDs.insert(id)
                                }
                            }
                        }
                    }
                    
                    // Sort
                    combinedItems.sort { item1, item2 in
                        guard let date1 = item1.createAt, let date2 = item2.createAt else { return false }
                        return date1 > date2
                    }
                    
                    allFetchedData = combinedItems
                    filteredAttendanceData = combinedItems
                    
                    print("Fetched filtered attendance: \(filteredAttendanceData.count) items for filters: \(selectedFilters.map { $0.text })")
                }
                
            } catch {
                guard !Task.isCancelled else { return }
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
        await loadTask?.value
    }
    
    
    // filter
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
    
    func cardInfo(for attendance: StudentItem) -> (
        checkInText: String,
        checkOutText: String,
        color: Color,
        checkInColor: Color,
        checkOutColor: Color?
    ) {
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
        let checkOutText = hasCheckOut ? checkOutStatus.text : "--"
        let checkOutColor: Color? = hasCheckOut ? checkOutStatus.color : nil
        
        return (checkInText, checkOutText, color, checkInStatus.color, checkOutColor)
    }
}

extension StudentAttendanceViewModel {
    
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
