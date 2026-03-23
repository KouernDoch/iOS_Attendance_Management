import SwiftUI
import Foundation
import Combine
import CoreXLSX
import UniformTypeIdentifiers

@MainActor
class ScheduleViewModel: ObservableObject {
    
    @Published var userRole: UserRoles = .admin
    @Published var isPopup: Bool = false
    @Published var isShowDownload: Bool = false
    @Published var showFileImporter: Bool = false
    @Published var selectedFilterDate: Set<String> = []
    @Published var selectedMonth: Int? = nil
    @Published var selectedYear: Int? = nil
    
    @Published var importedData: [String] = []
    @Published var importedSchedules: [ScheduleItem] = []
    @Published var errorMessage: String?
    @Published var isLoading = false
    @Published var showSuccessAlert = false
    @Published var successMessage = ""
    
    @Published var schedules: [ScheduleItem] = []
    @Published var scheduleResponse: ScheduleResponse?
    @Published var pagination: SchedulePagination?
    
    private var lastResetDate: Date?
    private var cancellables = Set<AnyCancellable>()
    private var loadTask: Task<Void, Never>?
    
    let filterDate = ["Weekday", "Weekend"]
    
    var filteredSchedules: [ScheduleItem] {
        guard !selectedFilterDate.isEmpty else { return schedules }
        
        return schedules.filter { schedule in
            let filterType = schedule.isWeekday ? "Weekday" : "Weekend"
            return selectedFilterDate.contains(filterType)
        }
    }
    
    init() {
        checkAndResetIfNeeded()
        setupBindings()
    }
    
    private func setupBindings() {
        $selectedFilterDate
            .dropFirst()
                .sink { [weak self] _ in
                    guard self != nil else { return }
                }
                .store(in: &cancellables)
    }
    
    func getSchedule(
        page: Int = 1,
        size: Int = 100,
        month: Int? = nil,
        year: Int? = nil,
        startDate: String? = nil,
        endDate: String? = nil,
        status: String? = nil,
        isWeekday: Bool? = nil,
        direction: String = "ASC"
    ) {
        isLoading = true
        loadTask?.cancel()
        
        loadTask = Task { [weak self] in
            guard let self = self else { return }
            
            await MainActor.run {
                self.isLoading = true
                self.errorMessage = nil
                
                // Store the selected month and year
                if let month = month {
                    self.selectedMonth = month
                }
                if let year = year {
                    self.selectedYear = year
                } else if month != nil {
                    self.selectedYear = Calendar.current.component(.year, from: Date())
                }
            }
            
            do {
                let finalYear = year ?? (month != nil ? Calendar.current.component(.year, from: Date()) : nil)
                
                print("Fetching schedule - page: \(page), size: \(size), month: \(month?.description ?? "nil"), year: \(finalYear?.description ?? "nil")")
                
                guard month == nil || finalYear != nil else {
                    await MainActor.run {
                        self.errorMessage = "Year is required when month is specified"
                        self.isLoading = false
                    }
                    return
                }
                
                let response = try await ScheduleService.shared.getSchedule(
                    page: page,
                    size: size,
                    month: month,
                    year: finalYear,
                    startDate: startDate,
                    endDate: endDate,
                    status: status,
                    isWeekday: isWeekday,
                    direction: direction
                )
                
                guard !Task.isCancelled else {
                    await MainActor.run {
                        self.isLoading = false
                    }
                    return
                }
                
                await MainActor.run {
                    print("Schedule response received - status: \(response.status), items count: \(response.payload.items.count)")
                    
                    let statusLower = response.status.lowercased()
                    if statusLower == "ok" || statusLower == "success" {
                        self.scheduleResponse = response
                        self.schedules = response.payload.items
                        self.pagination = response.payload.pagination
                        self.errorMessage = nil
                        print("Successfully loaded \(self.schedules.count) schedules")
                    } else {
                        if !response.payload.items.isEmpty {
                            self.scheduleResponse = response
                            self.schedules = response.payload.items
                            self.pagination = response.payload.pagination
                            self.errorMessage = nil
                            print("Status: \(response.status), but loaded \(self.schedules.count) schedules")
                        } else {
                            let errorMsg = response.message
                            self.errorMessage = errorMsg
                            print("API returned error: \(errorMsg)")
                        }
                    }
                    self.isLoading = false
                }
            } catch {
                guard !Task.isCancelled else {
                    await MainActor.run {
                        self.isLoading = false
                    }
                    return
                }
                
                await MainActor.run {
                    let errorDescription: String
                    if let networkError = error as? NetworkError {
                        errorDescription = networkError.errorDescription ?? networkError.localizedDescription
                    } else {
                        errorDescription = error.localizedDescription
                    }
                    
                    self.errorMessage = errorDescription
                    self.isLoading = false
                    print("Error fetching schedule: \(errorDescription)")
                    print("Full error: \(error)")
                }
            }
        }
    }
    
    func refreshSchedule(
        page: Int = 1,
        size: Int = 10,
        month: Int? = nil,
        year: Int? = nil,
        startDate: String? = nil,
        endDate: String? = nil,
        status: String? = nil,
        isWeekday: Bool? = nil,
        direction: String = "ASC"
    ) {
        scheduleResponse = nil
        schedules = []
        
        // Use stored selected month/year if not provided, otherwise use provided values
        let finalMonth = month ?? selectedMonth
        let finalYear = year ?? selectedYear ?? (finalMonth != nil ? Calendar.current.component(.year, from: Date()) : nil)
        
        getSchedule(
            page: page,
            size: size,
            month: finalMonth,
            year: finalYear,
            startDate: startDate,
            endDate: endDate,
            status: status,
            isWeekday: isWeekday,
            direction: direction
        )
    }
    
    func checkAndResetIfNeeded() {
        let calendar = Calendar.current
        let now = Date()
        
        if let lastReset = lastResetDate {
            if !calendar.isDate(lastReset, inSameDayAs: now) {
                importedSchedules.removeAll()
                lastResetDate = now
            }
        } else {
            lastResetDate = now
        }
    }
    
    func appendImportedSchedules(_ newSchedules: [ScheduleItem]) {
        checkAndResetIfNeeded()
        importedSchedules.append(contentsOf: newSchedules)
    }
    
    func toggle(_ item: String) {
        if selectedFilterDate.contains(item) {
            selectedFilterDate.remove(item)
        } else {
            selectedFilterDate.insert(item)
        }
    }
    
    func getFilteredSchedules() -> [ScheduleItem] {
        return filteredSchedules
    }
    
    func getSchedulesByStatus(_ status: String) -> [ScheduleItem] {
        return schedules.filter { $0.status.lowercased() == status.lowercased() }
    }
    
    func clearFilters() {
        selectedFilterDate.removeAll()
    }
    
    func clearError() {
        errorMessage = nil
    }
    
    func handleFileImport(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let fileURL = urls.first else {
                errorMessage = "No file selected"
                return
            }
            
            isLoading = true
            errorMessage = nil
            importedData.removeAll()
            
            guard fileURL.startAccessingSecurityScopedResource() else {
                errorMessage = "Failed to access file. Please grant permission."
                isLoading = false
                return
            }
            
            Task {
                defer {
                    fileURL.stopAccessingSecurityScopedResource()
                }
                
                do {
                    guard fileURL.pathExtension.lowercased() == "xlsx" else {
                        await MainActor.run {
                            self.errorMessage = "Unsupported file type. Please select a .xlsx file."
                            self.isLoading = false
                        }
                        return
                    }

                    let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".xlsx")
                    try? FileManager.default.removeItem(at: tempURL)
                    try FileManager.default.copyItem(at: fileURL, to: tempURL)

                    guard let file = XLSXFile(filepath: tempURL.path) else {
                        await MainActor.run {
                            self.errorMessage = "Failed to open XLSX file. Please ensure it's a valid Excel file."
                            self.isLoading = false
                        }
                        return
                    }

                    let sharedStrings = try? file.parseSharedStrings()

                    var collectedRows: [String] = []
                    var parsedSchedules: [ScheduleItem] = []
                    let currentDate = Date()
                    let dateFormatter = DateFormatter()
                    dateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'"
                    dateFormatter.timeZone = TimeZone(secondsFromGMT: 0)
                    let dateString = dateFormatter.string(from: currentDate)

                    for workbook in try file.parseWorkbooks() {
                        for (name, path) in try file.parseWorksheetPathsAndNames(workbook: workbook) {
                            let worksheet = try file.parseWorksheet(at: path)
                            let rows = worksheet.data?.rows ?? []
                            let dataRows = rows.count > 1 ? Array(rows.dropFirst()) : rows
                            
                            for row in dataRows {
                                var rowValues: [String] = Array(repeating: "", count: 6)
                                
                                for (_, cell) in row.cells.enumerated() {
                                    let refString = cell.reference.description
                                    let columnPart = refString.prefix { $0.isLetter }
                                    let columnIndex = getColumnIndex(fromColumn: String(columnPart))
                                    
                                    if columnIndex < 6 {
                                        var cellValue: String = ""
                                        
                                        if columnIndex == 2 || columnIndex == 3 {
                                            if let value = cell.value {
                                                let trimmedValue = value.trimmingCharacters(in: .whitespacesAndNewlines)
                                                
                                                if let decimalValue = Double(trimmedValue), isTimeDecimal(trimmedValue) {
                                                    cellValue = convertExcelTimeToFormattedString(decimalValue)
                                                } else {
                                                    if let sst = sharedStrings, let s = cell.stringValue(sst) {
                                                        let stringValue = s.trimmingCharacters(in: .whitespacesAndNewlines)
                                                        if let decimalValue = Double(stringValue), isTimeDecimal(stringValue) {
                                                            cellValue = convertExcelTimeToFormattedString(decimalValue)
                                                        } else {
                                                            cellValue = stringValue
                                                        }
                                                    } else {
                                                        cellValue = trimmedValue
                                                    }
                                                }
                                            } else if let sst = sharedStrings, let s = cell.stringValue(sst) {
                                                let trimmedValue = s.trimmingCharacters(in: .whitespacesAndNewlines)
                                                if let decimalValue = Double(trimmedValue), isTimeDecimal(trimmedValue) {
                                                    cellValue = convertExcelTimeToFormattedString(decimalValue)
                                                } else {
                                                    cellValue = trimmedValue
                                                }
                                            }
                                        } else {
                                            if let sst = sharedStrings, let s = cell.stringValue(sst) {
                                                cellValue = s.trimmingCharacters(in: .whitespacesAndNewlines)
                                            } else if let value = cell.value {
                                                cellValue = value.trimmingCharacters(in: .whitespacesAndNewlines)
                                            }
                                        }
                                        
                                        rowValues[columnIndex] = cellValue
                                    }
                                }
                                
                                let hasData = rowValues.contains { !$0.isEmpty }
                                
                                if hasData {
                                    collectedRows.append(rowValues.joined(separator: ", "))
                                    
                                    let instructorName = safeGetValue(rowValues, index: 0)
                                    _ = safeGetValue(rowValues, index: 1)
                                    let startTime = safeGetValue(rowValues, index: 2)
                                    let endTime = safeGetValue(rowValues, index: 3)
                                    let weekdayTypeString = safeGetValue(rowValues, index: 4)
                                    let statusString = safeGetValue(rowValues, index: 5)
                                    
                                    let duration = calculateDuration(startTime: startTime, endTime: endTime)
                                    let weekdayType = parseDayType(weekdayTypeString)
                                    let status = parseScheduleStatus(statusString)
                                    
                                    let scheduleItem = ScheduleItem(
                                        standbyInstructorID: UUID().uuidString,
                                        dutyDate: dateFormatter.string(from: currentDate),
                                        instructor: [
                                            StandByInstructor(
                                                userID: UUID().uuidString,
                                                fullName: instructorName,
                                                email: "",
                                                userInfo: StandByInstructorUserInfo(
                                                    role: "instructor",
                                                    imageURL: nil,
                                                    phoneNumber: nil,
                                                    username:nil
//                                                    additionalProp1: nil,
//                                                    additionalProp2: nil,
//                                                    additionalProp3: nil
                                                ),
//                                                className: nil
                                                createdAt: nil,
                                                updatedAt: nil
                                            )
                                        ],
                                        startTime: startTime,
                                        endTime: endTime,
                                        isWeekday: weekdayType == .Weekday,
                                        status: status.rawValue,
                                        isApproved: status == .Approved,
                                        isCompleted: false,
                                        totalStudentOvertimes: 0,
                                        studentsWithOvertime: [],
                                        createdAt: dateString,
                                        updatedAt: dateString,
                                        duration: duration == "--" ? nil : duration,
                                        objective: nil
                                    )
                                    
                                    parsedSchedules.append(scheduleItem)
                                }
                            }
                            print("Imported worksheet: \(name ?? " ") with \(rows.count) rows")
                        }
                    }

                    await MainActor.run {
                        self.importedData = collectedRows
                        self.appendImportedSchedules(parsedSchedules)
                        if parsedSchedules.isEmpty {
                            self.errorMessage = "No data found in the Excel file"
                        } else {
                            let rowCount = parsedSchedules.count
                            let totalCount = self.importedSchedules.count
                            self.successMessage = "Successfully imported \(rowCount) row\(rowCount == 1 ? "" : "s"). Total: \(totalCount) schedule\(totalCount == 1 ? "" : "s")"
                            self.showSuccessAlert = true
                        }
                        self.isLoading = false
                    }
                } catch {
                    await MainActor.run {
                        self.errorMessage = "Error reading Excel file: \(error.localizedDescription)"
                        self.isLoading = false
                    }
                    print("Error reading Excel file: \(error)")
                }
            }
            
        case .failure(let error):
            errorMessage = "Failed to import file: \(error.localizedDescription)"
            isLoading = false
        }
    }
    
    private func getColumnIndex(fromColumn column: String) -> Int {
        let columnUpper = column.uppercased()
        var index = 0
        for char in columnUpper {
            if let scalar = char.unicodeScalars.first {
                index = index * 26 + Int(scalar.value) - Int(Unicode.Scalar("A").value) + 1
            }
        }
        return index - 1
    }
    
    private func safeGetValue(_ array: [String], index: Int) -> String {
        guard index < array.count else { return "--" }
        let value = array[index]
        return value.isEmpty ? "--" : value
    }
    
    private func calculateDuration(startTime: String, endTime: String) -> String {
        if startTime == "--" || endTime == "--" || startTime.isEmpty || endTime.isEmpty {
            return "--"
        }
        
        guard let startMinutes = parseTimeToMinutes(startTime),
              let endMinutes = parseTimeToMinutes(endTime) else {
            return "--"
        }
        
        guard startMinutes >= 0, startMinutes < 24 * 60,
              endMinutes >= 0, endMinutes < 24 * 60 else {
            return "--"
        }
        
        var durationMinutes = endMinutes - startMinutes
        
        if durationMinutes < 0 {
            durationMinutes += 24 * 60
        }
        
        // Validate duration is reasonable (not more than 24 hours)
        guard durationMinutes >= 0, durationMinutes <= 24 * 60 else {
            return "--"
        }
        
        let hours = durationMinutes / 60
        let minutes = durationMinutes % 60
        
        guard hours >= 0, hours <= 24, minutes >= 0, minutes < 60 else {
            return "--"
        }
        
        return String(format: "%d:%02d", hours, minutes)
    }
    
    private func convertExcelTimeToFormattedString(_ excelTime: Double) -> String {
        let normalizedTime = excelTime.truncatingRemainder(dividingBy: 1.0)
        if normalizedTime < 0 {
            let adjustedTime = normalizedTime + 1.0
            return convertExcelTimeToFormattedString(adjustedTime)
        }
        
        let totalSeconds = normalizedTime * 24 * 60 * 60
        let totalMinutes = Int(round(totalSeconds / 60))
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60
        
        let hour12: Int
        let period: String
        
        if hours == 0 {
            hour12 = 12
            period = "AM"
        } else if hours == 12 {
            hour12 = 12
            period = "PM"
        } else if hours > 12 {
            hour12 = hours - 12
            period = "PM"
        } else {
            hour12 = hours
            period = "AM"
        }
        
        return String(format: "%02d:%02d %@", hour12, minutes, period)
    }
    
    private func isTimeDecimal(_ value: String) -> Bool {
        guard let decimal = Double(value) else { return false }
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.contains(":") || trimmed.lowercased().contains("am") || trimmed.lowercased().contains("pm") {
            return false
        }
        return decimal >= 0 && decimal < 2
    }
    
    private func parseTimeToMinutes(_ timeString: String) -> Int? {
        let trimmed = timeString.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let withoutPeriod = trimmed.replacingOccurrences(of: "am", with: "").replacingOccurrences(of: "pm", with: "").trimmingCharacters(in: .whitespacesAndNewlines)
        let components = withoutPeriod.split(separator: ":")
        guard components.count == 2,
              let hour = Int(components[0]),
              let minute = Int(components[1]) else {
            return nil
        }
        
        var hour24 = hour
        if trimmed.contains("pm") && hour != 12 {
            hour24 = hour + 12
        } else if trimmed.contains("am") && hour == 12 {
            hour24 = 0
        }
        
        return hour24 * 60 + minute
    }
    
    private func parseShift(_ value: String) -> Shift {
        let lowercased = value.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        if lowercased == "--" || lowercased.isEmpty {
            return .Morning
        }
        if lowercased.contains("morning") {
            return .Morning
        } else if lowercased.contains("afternoon") {
            return .Afternoon
        }
        return .Morning
    }
    
    private func parseDayType(_ value: String) -> DayType {
        let lowercased = value.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        if lowercased == "--" || lowercased.isEmpty {
            return .Weekday
        }
        if lowercased.contains("weekend") {
            return .Weekend
        } else if lowercased.contains("weekday") {
            return .Weekday
        }
        return .Weekday
    }
    
    private func parseScheduleStatus(_ value: String) -> ScheduleStatus {
        let lowercased = value.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        if lowercased == "--" || lowercased.isEmpty {
            return .Padding
        }
        if lowercased.contains("approved") {
            return .Approved
        } else if lowercased.contains("rejected") {
            return .Rejected
        } else if lowercased.contains("pending") || lowercased.contains("padding") {
            return .Padding
        }
        return .Padding
    }
    
    func parseShift(from startTime: String) -> Shift {
        let hour = Int(startTime.prefix(2)) ?? 0
        
        if hour >= 6 && hour < 12 {
            return .Morning
        } else if hour >= 12 && hour < 17 {
            return .Afternoon
        }
        return .Morning
    }
    
    func parseStatus(from statusString: String) -> ScheduleStatus {
        switch statusString.lowercased() {
        case "pending":
            return .Padding
        case "approved":
            return .Approved
        case "rejected":
            return .Rejected
        default:
            return .Padding
        }
    }
    
    deinit {
        loadTask?.cancel()
        cancellables.removeAll()
    }
}
