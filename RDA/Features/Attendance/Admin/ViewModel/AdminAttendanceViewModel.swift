import SwiftUI
import Foundation

@MainActor
class AdminAttendanceViewModel: ObservableObject {
    
    @Published var data: AdminAttendanceResponse?
    @Published var adminPayload: AdminPayload?
    @Published var errorMessage: String?
    @Published var searchText: String = ""
    @Published var selectedMonth: String?
    @Published var selectedMonthNumber: Int?
    @Published var isLoading: Bool = false
    
    @Published var selectedFilters: Set<AttendanceStatus> = []
    @Published var filteredAttendanceData: [AdminAttendanceItem] = []
    
    @Published var isProcessingAction = false
    @Published var actionError: String?
    @Published var actionSuccessMessage: String?
    
    // Track applied filter state to prevent unwanted reloads
    private var appliedFilterRole: String?
    private var appliedFilterClassId: String?
    private var appliedFilterAttendanceStatus: String?
    private var appliedFilterFromDate: String?
    private var appliedFilterToDate: String?
    private var hasAppliedFilters: Bool {
        return appliedFilterRole != nil ||
               appliedFilterClassId != nil ||
               appliedFilterAttendanceStatus != nil ||
               appliedFilterFromDate != nil ||
               appliedFilterToDate != nil
    }
    
    private var hasInitialLoad = false
    private let alertManager = NativeAlertManager.shared

    
    init() {}
    
    func allAttendance() async {
        // Only clear filters if no filters are currently applied
        // This prevents resetting data when filters are active
        if !hasAppliedFilters && selectedMonthNumber == nil {
            clearMonthFilter()
        } else {
            // If filters are applied, re-apply them instead of loading all
            if hasAppliedFilters {
                await reapplyFilters()
                return
            } else if let monthNumber = selectedMonthNumber {
                await filterByMonth(monthNumber)
                return
            }
        }
        
        do {
            let response = try await AttendanceService.shared.getAllAttendance()
            data = response
            adminPayload = response.payload
            applyLocalFilters()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func refreshAttendance() async {
        // Re-apply current filters (combine month and sheet filters if both exist)
        if hasAppliedFilters && selectedMonthNumber != nil {
            // Both filters active - combine them
            let calendar = Calendar.current
            let currentYear = calendar.component(.year, from: Date())
            var startComponents = DateComponents()
            startComponents.year = currentYear
            startComponents.month = selectedMonthNumber!
            startComponents.day = 1
            guard let firstDay = calendar.date(from: startComponents) else { return }
            let range = calendar.range(of: .day, in: .month, for: firstDay)
            let lastDay = calendar.date(byAdding: DateComponents(day: (range?.count ?? 1) - 1), to: firstDay)!
            
            adminPayload = nil
            data = nil
            await applyCombinedFilters(monthStartDate: firstDay.toDateString(), monthEndDate: lastDay.toDateString())
        } else if hasAppliedFilters {
            // Only sheet filters
            adminPayload = nil
            data = nil
            await reapplyFilters()
        } else if let monthNumber = selectedMonthNumber {
            // Only month filter
            adminPayload = nil
            data = nil
            await filterByMonth(monthNumber)
        } else {
            // No filters applied, load all attendance
            await allAttendance()
        }
    }
    
    private func reapplyFilters() async {
        // Re-apply the stored filter parameters
        await applyFilters(
            role: appliedFilterRole,
            classId: appliedFilterClassId,
            attendanceStatus: appliedFilterAttendanceStatus,
            fromDate: appliedFilterFromDate,
            toDate: appliedFilterToDate
        )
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
        selectedMonthNumber = month
        
        // If sheet filters are applied, combine month filter with them
        if hasAppliedFilters {
            await applyCombinedFilters(monthStartDate: firstDay.toDateString(), monthEndDate: lastDay.toDateString())
        } else {
            // Only month filter, fetch with month date range
            await fetchWithMonthFilter(firstDay: firstDay, lastDay: lastDay, month: month, year: currentYear)
        }
    }
    
    private func fetchWithMonthFilter(firstDay: Date, lastDay: Date, month: Int, year: Int) async {
        // Clear existing data before fetching to prevent showing stale data
        adminPayload = nil
        data = nil
        
        do {
            let response = try await AttendanceService.shared.getAllAttendance(
                fromDate: firstDay.toDateString(),
                toDate: lastDay.toDateString()
            )
            data = response
            
            // Filter items client-side to ensure they match the selected month
            if let originalPayload = response.payload, let items = originalPayload.items {
                let filteredItems = items.filter { item in
                    guard let createAt = item.createAt else { return false }
                    return isDateInMonth(createAt, month: month, year: year)
                }
                adminPayload = AdminPayload(items: filteredItems, pagination: originalPayload.pagination)
            } else {
                adminPayload = response.payload
            }
            
            applyLocalFilters()
        } catch {
            errorMessage = error.localizedDescription
            adminPayload = nil
        }
    }
    
    private func applyCombinedFilters(monthStartDate: String, monthEndDate: String) async {
        // Combine month filter with sheet filters
        // Use month dates if sheet dates are not set, otherwise use intersection
        let finalFromDate: String?
        let finalToDate: String?
        
        if let sheetFromDate = appliedFilterFromDate, let sheetToDate = appliedFilterToDate {
            // Both sheet dates exist - use the intersection (more restrictive range)
            // For simplicity, use sheet dates as they're user-selected
            finalFromDate = sheetFromDate
            finalToDate = sheetToDate
        } else {
            // Use month dates
            finalFromDate = monthStartDate
            finalToDate = monthEndDate
        }
        
        // Clear existing data before fetching
        adminPayload = nil
        data = nil
        
        do {
            let response = try await AttendanceService.shared.getAllAttendance(
                role: appliedFilterRole,
                classId: appliedFilterClassId,
                attendanceStatus: appliedFilterAttendanceStatus,
                fromDate: finalFromDate,
                toDate: finalToDate
            )
            data = response
            
            // Additional client-side filtering for month if needed
            if let originalPayload = response.payload, let items = originalPayload.items, let monthNum = selectedMonthNumber {
                let calendar = Calendar.current
                let currentYear = calendar.component(.year, from: Date())
                let filteredItems = items.filter { item in
                    guard let createAt = item.createAt else { return false }
                    return isDateInMonth(createAt, month: monthNum, year: currentYear)
                }
                adminPayload = AdminPayload(items: filteredItems, pagination: originalPayload.pagination)
            } else {
                adminPayload = response.payload
            }
            
            applyLocalFilters()
        } catch {
            errorMessage = error.localizedDescription
            adminPayload = nil
        }
    }
    
    private func isDateInMonth(_ dateString: String, month: Int, year: Int) -> Bool {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        
        // Try multiple date formats that might be returned from the API
        let possibleFormats = [
            "yyyy-MM-dd",
            "dd MMMM yyyy",
            "dd MMM yyyy",
            "EEEE, dd MMMM yyyy",
            "dd-MM-yyyy"
        ]
        
        for format in possibleFormats {
            formatter.dateFormat = format
            if let date = formatter.date(from: dateString) {
                let calendar = Calendar.current
                let dateMonth = calendar.component(.month, from: date)
                let dateYear = calendar.component(.year, from: date)
                return dateMonth == month && dateYear == year
            }
        }
        
        return false
    }
    
    func clearMonthFilter() {
        selectedMonth = nil
        selectedMonthNumber = nil
    }
    
    func loadInitialData() async {
        // Only load initial data if not already loaded
        guard !hasInitialLoad else { return }
        hasInitialLoad = true
        
        isLoading = true
        await allAttendance()
        isLoading = false
    }
    
    func showCheckInConfirmation(userId: String, attendanceID: String) {
        alertManager.showConfirmation(
            title: "confirm_check_in",
            message:  "confirm_mark_checked_in",
            confirmTitle: "yes_check_in",
            cancelTitle: "cancel",
            confirmAction: {
                Task {
                    await self.swipeForUpdateCheckIn(userId, attendanceID)
                }
            },
            cancelAction: {
                print("Check-in cancelled")
            }
        )
    }
    
    func showCheckOutConfirmation(userId: String, attendanceID: String) {
        alertManager.showConfirmation(
            title: "confirm_check_out",
            message: "confirm_mark_checked_out",
            confirmTitle: "yes_check_out",
            cancelTitle: "cancel",
            confirmAction: {
                Task {
                    await self.swipeForUpdateCheckOut(userId, attendanceID)
                }
            },
            cancelAction: {
                print("Check-out cancelled")
            }
        )
    }
    
    func swipeForUpdateCheckIn(_ userId : String, _ attendanceID: String) async {
        isProcessingAction = true
        actionError = nil
        actionSuccessMessage = nil
        
        do {
            let response = try await AttendanceService.shared.swipeToUpdateCheckIn(userId: userId, attendanceID: attendanceID)
            actionSuccessMessage = response.error
            
            alertManager.showSuccess(
                title: "success",
                message: response.error ?? "check_in_updated_successfully",
                buttonTitle: "ok"
            )
            
            await refreshAttendance()
        } catch {
            actionError = error.localizedDescription
            alertManager.showError(
                title: "check_in_failed",
                message: error.localizedDescription,
                buttonTitle: "ok"
            )
        }
        
        isProcessingAction = false
    }
    
    func swipeForUpdateCheckOut(_ userId : String, _ attendanceID: String) async {
        isProcessingAction = true
        actionError = nil
        actionSuccessMessage = nil
        
        do {
            let response = try await AttendanceService.shared.swipeToUpdateCheckOut(userId: userId, attendanceID: attendanceID)
            actionSuccessMessage = response.error
            
            alertManager.showSuccess(
                title: "success",
                message: response.error ?? "check_out_updated_successfully",
                buttonTitle: "ok"
            )
            
            await refreshAttendance()
        } catch {
            actionError = error.localizedDescription
            alertManager.showError(
                title: "check_out_failed",
                message: error.localizedDescription,
                buttonTitle: "OK"
            )
        }
        
        isProcessingAction = false
    }
    
    func applyFilters(
        role: String?,
        classId: String?,
        attendanceStatus: String?,
        fromDate: String?,
        toDate: String?
    ) async {
        // Check if all filters are nil (clearing filters)
        let allFiltersNil = role == nil && classId == nil && attendanceStatus == nil && fromDate == nil && toDate == nil
        
        if allFiltersNil {
            // Clear all filter state and load all attendance
            clearAllFilters()
            adminPayload = nil
            data = nil
            await allAttendance()
            return
        }
        
        // Store filter parameters so we can re-apply them on refresh
        appliedFilterRole = role
        appliedFilterClassId = classId
        appliedFilterAttendanceStatus = attendanceStatus
        appliedFilterFromDate = fromDate
        appliedFilterToDate = toDate
        
        // Don't clear month filter - combine with sheet filters instead
        // If month filter is active, combine it with sheet filters
        if let monthNumber = selectedMonthNumber {
            let calendar = Calendar.current
            let currentYear = calendar.component(.year, from: Date())
            var startComponents = DateComponents()
            startComponents.year = currentYear
            startComponents.month = monthNumber
            startComponents.day = 1
            guard let firstDay = calendar.date(from: startComponents) else { return }
            let range = calendar.range(of: .day, in: .month, for: firstDay)
            let lastDay = calendar.date(byAdding: DateComponents(day: (range?.count ?? 1) - 1), to: firstDay)!
            
            await applyCombinedFilters(monthStartDate: firstDay.toDateString(), monthEndDate: lastDay.toDateString())
        } else {
            // No month filter, just apply sheet filters
            await fetchWithSheetFilters(role: role, classId: classId, attendanceStatus: attendanceStatus, fromDate: fromDate, toDate: toDate)
        }
    }
    
    private func fetchWithSheetFilters(role: String?, classId: String?, attendanceStatus: String?, fromDate: String?, toDate: String?) async {
        // Clear existing data before fetching to prevent showing stale data
        adminPayload = nil
        data = nil
        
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
            adminPayload = nil
        }
    }
    
    func clearAllFilters() {
        // Clear all filter state
        appliedFilterRole = nil
        appliedFilterClassId = nil
        appliedFilterAttendanceStatus = nil
        appliedFilterFromDate = nil
        appliedFilterToDate = nil
        clearMonthFilter()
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
                (item.attendanceUserDTO?.userName?.lowercased().contains(query) ?? false)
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
        let studentKeywords = ["Class", "Student"]
        return studentKeywords.contains(where: { info.contains($0) })
    }
}

extension AdminAttendanceViewModel {
    
    func formatDateSlash(_ dateString: String) -> String {
        let inputFormatter = DateFormatter()
        inputFormatter.locale = Locale(identifier: "en_US_POSIX")
        inputFormatter.dateFormat = "dd MMMM yyyy"
        
        let outputFormatter = DateFormatter()
        outputFormatter.dateFormat = "dd/MM/yyyy"
        
        if let date = inputFormatter.date(from: dateString) {
            return outputFormatter.string(from: date)
        } else {
            return dateString
        }
    }
    
    func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMM yyyy"
        return formatter.string(from: date)
    }
}
