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
    
    // Pagination state
    @Published var currentPage: Int = 1
    @Published var pageSize: Int = 4
    @Published var hasMorePages: Bool = true
    @Published var isLoadingMore: Bool = false
    
    private var appliedFilterRole: String?
    private var appliedFilterClassId: String?
    private var appliedFilterAttendanceStatus: String?
    private var appliedFilterFromDate: String?
    private var appliedFilterToDate: String?
    private var appliedFilterDate: String?
    private var appliedFilterName: String?
    private var hasAppliedFilters: Bool {
        return appliedFilterRole != nil ||
               appliedFilterClassId != nil ||
               appliedFilterAttendanceStatus != nil ||
               appliedFilterFromDate != nil ||
               appliedFilterToDate != nil ||
               appliedFilterDate != nil ||
               appliedFilterName != nil
    }
    
    private var hasInitialLoad = false
    private let alertManager = NativeAlertManager.shared

    
    init() {}
    
    func allAttendance() async {
        currentPage = 1
        hasMorePages = true
        
        if !hasAppliedFilters && selectedMonthNumber == nil {
            clearMonthFilter()
        } else {
            if hasAppliedFilters {
                await reapplyFilters()
                return
            } else if let monthNumber = selectedMonthNumber {
                await filterByMonth(monthNumber)
                return
            }
        }
        
        do {
            let response = try await AttendanceService.shared.getAllAttendance(
                page: currentPage,
                size: pageSize,
                role: nil,
                classId: nil,
                attendanceStatus: nil,
                fromDate: nil,
                toDate: nil,
                date: appliedFilterDate,
                name: appliedFilterName
            )
            data = response
            adminPayload = response.payload
            updatePaginationState(from: response.payload?.pagination)
            applyLocalFilters()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func loadMoreAttendance() async {
        guard !isLoadingMore && hasMorePages else { return }
        
        isLoadingMore = true
        
        try? await Task.sleep(nanoseconds: 500_000)
        
        currentPage += 1
        
        do {
            let response: AdminAttendanceResponse
            
            if hasAppliedFilters && selectedMonthNumber != nil {
                let calendar = Calendar.current
                let currentYear = calendar.component(.year, from: Date())
                var startComponents = DateComponents()
                startComponents.year = currentYear
                startComponents.month = selectedMonthNumber!
                startComponents.day = 1
                guard let firstDay = calendar.date(from: startComponents) else {
                    isLoadingMore = false
                    return
                }
                let range = calendar.range(of: .day, in: .month, for: firstDay)
                let lastDay = calendar.date(byAdding: DateComponents(day: (range?.count ?? 1) - 1), to: firstDay)!
                
                let finalFromDate = appliedFilterFromDate ?? firstDay.toDateString()
                let finalToDate = appliedFilterToDate ?? lastDay.toDateString()
                
                response = try await AttendanceService.shared.getAllAttendance(
                    page: currentPage,
                    size: pageSize,
                    role: appliedFilterRole,
                    classId: appliedFilterClassId,
                    attendanceStatus: appliedFilterAttendanceStatus,
                    fromDate: finalFromDate,
                    toDate: finalToDate,
                    date: appliedFilterDate,
                    name: appliedFilterName
                )
            } else if hasAppliedFilters {
                response = try await AttendanceService.shared.getAllAttendance(
                    page: currentPage,
                    size: pageSize,
                    role: appliedFilterRole,
                    classId: appliedFilterClassId,
                    attendanceStatus: appliedFilterAttendanceStatus,
                    fromDate: appliedFilterFromDate,
                    toDate: appliedFilterToDate,
                    date: appliedFilterDate,
                    name: appliedFilterName
                )
            } else if let monthNumber = selectedMonthNumber {
                let calendar = Calendar.current
                let currentYear = calendar.component(.year, from: Date())
                var startComponents = DateComponents()
                startComponents.year = currentYear
                startComponents.month = monthNumber
                startComponents.day = 1
                guard let firstDay = calendar.date(from: startComponents) else {
                    isLoadingMore = false
                    return
                }
                let range = calendar.range(of: .day, in: .month, for: firstDay)
                let lastDay = calendar.date(byAdding: DateComponents(day: (range?.count ?? 1) - 1), to: firstDay)!
                
                response = try await AttendanceService.shared.getAllAttendance(
                    page: currentPage,
                    size: pageSize,
                    role: nil,
                    classId: nil,
                    attendanceStatus: nil,
                    fromDate: firstDay.toDateString(),
                    toDate: lastDay.toDateString(),
                    date: appliedFilterDate,
                    name: appliedFilterName
                )
            } else {
                response = try await AttendanceService.shared.getAllAttendance(
                    page: currentPage,
                    size: pageSize,
                    role: nil,
                    classId: nil,
                    attendanceStatus: nil,
                    fromDate: nil,
                    toDate: nil,
                    date: appliedFilterDate,
                    name: appliedFilterName
                )
            }
            
            if let newItems = response.payload?.items, !newItems.isEmpty {
                let existingItems = adminPayload?.items ?? []
                let combinedItems = existingItems + newItems
                adminPayload = AdminPayload(items: combinedItems, pagination: response.payload?.pagination)
                updatePaginationState(from: response.payload?.pagination)
                applyLocalFilters()
            } else {
                hasMorePages = false
            }
            
            isLoadingMore = false
        } catch {
            errorMessage = error.localizedDescription
            isLoadingMore = false
            currentPage -= 1
        }
    }
    
    private func updatePaginationState(from pagination: AdminPagination?) {
        guard let pagination = pagination else {
            hasMorePages = false
            return
        }
        
        let currentPageNum = pagination.currentPage ?? currentPage
        let totalPages = pagination.totalPages ?? 1
        
        hasMorePages = currentPageNum < totalPages
    }
    
    func refreshAttendance() async {
        if hasAppliedFilters && selectedMonthNumber != nil {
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
            adminPayload = nil
            data = nil
            await reapplyFilters()
        } else if let monthNumber = selectedMonthNumber {
            adminPayload = nil
            data = nil
            await filterByMonth(monthNumber)
        } else {
            await allAttendance()
        }
    }
    
    private func reapplyFilters() async {
        await applyFilters(
            role: appliedFilterRole,
            classId: appliedFilterClassId,
            attendanceStatus: appliedFilterAttendanceStatus,
            fromDate: appliedFilterFromDate,
            toDate: appliedFilterToDate,
            date: appliedFilterDate,
            name: appliedFilterName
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
        
        if hasAppliedFilters {
            await applyCombinedFilters(monthStartDate: firstDay.toDateString(), monthEndDate: lastDay.toDateString())
        } else {
            await fetchWithMonthFilter(firstDay: firstDay, lastDay: lastDay, month: month, year: currentYear)
        }
    }
    func filterByMonthV2(_ month: Int) async {
        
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
        
        if hasAppliedFilters {
            await applyCombinedFilters(monthStartDate: firstDay.toDateString(), monthEndDate: lastDay.toDateString())
        } else {
            await fetchWithMonthFilter(firstDay: firstDay, lastDay: lastDay, month: month, year: currentYear)
        }
    }
    
    private func fetchWithMonthFilter(firstDay: Date, lastDay: Date, month: Int, year: Int) async {
        currentPage = 1
        hasMorePages = true
        adminPayload = nil
        data = nil
        
        do {
            let response = try await AttendanceService.shared.getAllAttendance(
                page: currentPage,
                size: pageSize,
                role: nil,
                classId: nil,
                attendanceStatus: nil,
                fromDate: firstDay.toDateString(),
                toDate: lastDay.toDateString(),
                date: appliedFilterDate,
                name: appliedFilterName
            )
            data = response
            
            if let originalPayload = response.payload, let items = originalPayload.items {
                let filteredItems = items.filter { item in
                    guard let createAt = item.createAt else { return false }
                    return isDateInMonth(createAt, month: month, year: year)
                }
                adminPayload = AdminPayload(items: filteredItems, pagination: originalPayload.pagination)
                updatePaginationState(from: originalPayload.pagination)
            } else {
                adminPayload = response.payload
                updatePaginationState(from: response.payload?.pagination)
            }
            
            applyLocalFilters()
        } catch {
            errorMessage = error.localizedDescription
            adminPayload = nil
        }
    }
    
    private func applyCombinedFilters(monthStartDate: String, monthEndDate: String) async {
        // Reset pagination when filtering
        currentPage = 1
        hasMorePages = true
        
        let finalFromDate: String?
        let finalToDate: String?
        
        if let sheetFromDate = appliedFilterFromDate, let sheetToDate = appliedFilterToDate {
            finalFromDate = sheetFromDate
            finalToDate = sheetToDate
        } else {
            finalFromDate = monthStartDate
            finalToDate = monthEndDate
        }
        
        adminPayload = nil
        data = nil
        
        do {
            let response = try await AttendanceService.shared.getAllAttendance(
                page: currentPage,
                size: pageSize,
                role: appliedFilterRole,
                classId: appliedFilterClassId,
                attendanceStatus: appliedFilterAttendanceStatus,
                fromDate: finalFromDate,
                toDate: finalToDate,
                date: appliedFilterDate,
                name: appliedFilterName
            )
            data = response
            
            if let originalPayload = response.payload, let items = originalPayload.items, let monthNum = selectedMonthNumber {
                let calendar = Calendar.current
                let currentYear = calendar.component(.year, from: Date())
                let filteredItems = items.filter { item in
                    guard let createAt = item.createAt else { return false }
                    return isDateInMonth(createAt, month: monthNum, year: currentYear)
                }
                adminPayload = AdminPayload(items: filteredItems, pagination: originalPayload.pagination)
                updatePaginationState(from: originalPayload.pagination)
            } else {
                adminPayload = response.payload
                updatePaginationState(from: response.payload?.pagination)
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
        toDate: String?,
        date: String? = nil,
        name: String? = nil
    ) async {
        let allFiltersNil = role == nil && classId == nil && attendanceStatus == nil && fromDate == nil && toDate == nil && date == nil && name == nil
        
        if allFiltersNil {
            clearAllFilters()
            adminPayload = nil
            data = nil
            await allAttendance()
            return
        }
        
        appliedFilterRole = role
        appliedFilterClassId = classId
        appliedFilterAttendanceStatus = attendanceStatus
        appliedFilterFromDate = fromDate
        appliedFilterToDate = toDate
        appliedFilterDate = date
        appliedFilterName = name
        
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
            await fetchWithSheetFilters(role: role, classId: classId, attendanceStatus: attendanceStatus, fromDate: fromDate, toDate: toDate, date: date, name: name)
        }
    }
    
    private func fetchWithSheetFilters(role: String?, classId: String?, attendanceStatus: String?, fromDate: String?, toDate: String?, date: String?, name: String?) async {
        // Reset pagination when filtering
        currentPage = 1
        hasMorePages = true
        
        adminPayload = nil
        data = nil
        
        do {
            let response = try await AttendanceService.shared.getAllAttendance(
                page: currentPage,
                size: pageSize,
                role: role,
                classId: classId,
                attendanceStatus: attendanceStatus,
                fromDate: fromDate,
                toDate: toDate,
                date: date,
                name: name
            )
            data = response
            adminPayload = response.payload
            updatePaginationState(from: response.payload?.pagination)
            applyLocalFilters()
        } catch {
            errorMessage = error.localizedDescription
            adminPayload = nil
        }
    }
    
    func clearAllFilters() {
        appliedFilterRole = nil
        appliedFilterClassId = nil
        appliedFilterAttendanceStatus = nil
        appliedFilterFromDate = nil
        appliedFilterToDate = nil
        appliedFilterDate = nil
        appliedFilterName = nil
        searchText = ""
        clearMonthFilter()
    }
    
    func updateSearchText(_ text: String) {
        searchText = text
        let trimmedName = text.isEmpty ? nil : text.trimmingCharacters(in: .whitespacesAndNewlines)
        appliedFilterName = (trimmedName?.isEmpty ?? true) ? nil : trimmedName
        
        Task {
            await refreshAttendance()
        }
    }
    
    private func applyLocalFilters() {
        guard let items = adminPayload?.items else {
            filteredAttendanceData = []
            return
        }
        
        // Since we're using API search now, just display all items from the API response
        filteredAttendanceData = items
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
