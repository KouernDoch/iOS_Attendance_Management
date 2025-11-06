import SwiftUI
import UniformTypeIdentifiers
import CoreXLSX

struct UploadButton: View {
    @EnvironmentObject var languageManager: LanguageManager
    @ObservedObject var scheduleViewModel: ScheduleViewModel
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            
            Button(action: {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.7, blendDuration: 0.1)) {
                    scheduleViewModel.isPopup.toggle()
                }
            }){
                Capsule()
                    .fill(.secon)
                    .frame(width: 50, height: 50)
                    .overlay{
                        Image(systemName: scheduleViewModel.isPopup ? "multiply" :"plus")
                            .frame(width: 15, height: 15, alignment: .center)
                            .foregroundColor(.white)
                            .rotationEffect(.degrees(scheduleViewModel.isPopup ? 45 : 0))
                    }
                    .scaleEffect(scheduleViewModel.isPopup ? 1.1 : 1.0)
                    .shadow(radius: scheduleViewModel.isPopup ? 8 : 4, x: 0, y: scheduleViewModel.isPopup ? 4 : 2)
            }
            .padding(.trailing, 16)
            .padding(.bottom, 55)
            .animation(.spring(response: 0.4, dampingFraction: 0.7), value: scheduleViewModel.isPopup)
            
            if scheduleViewModel.isPopup {
                VStack(spacing: 10) {
                    Button(action: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            scheduleViewModel.isPopup = false
                            scheduleViewModel.showFileImporter = true
                        }
                    }) {
                        HStack(spacing: 12) {
                            Image("document-text")
                                .foregroundColor(.white)
                                .frame(width: 20, height: 20)
                                .padding()
                                .background(.prime)
                                .clipShape(.capsule)
                                .scaleEffect(scheduleViewModel.isPopup ? 1.0 : 0.8)
                            
                            Text(languageManager.localizedString(forKey: "upload_excel"))
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                                .bold()
                                .foregroundColor(.prime)
                            Spacer()
                        }
                        .frame(width: 240)
                        .padding(6)
                        .background(.white)
                        .clipShape(.capsule)
                        .shadow(radius: 4, x: 0, y: 2)
                    }
                    .transition(.asymmetric(
                        insertion: .scale(scale: 0.8)
                            .combined(with: .opacity)
                            .combined(with: .offset(y: 20))
                            .animation(.spring(response: 0.5, dampingFraction: 0.8)
                                .delay(0.1)),
                        removal: .scale(scale: 0.8)
                            .combined(with: .opacity)
                            .combined(with: .offset(y: 20))
                            .animation(.spring(response: 0.3, dampingFraction: 0.8))
                    ))
                }
                .padding(.trailing, 16)
                .offset(y: -120)
                .transition(.asymmetric(
                    insertion: .scale(scale: 0.9)
                        .combined(with: .opacity)
                        .combined(with: .offset(y: 20)),
                    removal: .scale(scale: 0.9)
                        .combined(with: .opacity)
                        .combined(with: .offset(y: 20))
                ))
            }
            
        }
        .background {
            Color.clear
                .frame(width: 0, height: 0)
                .fileImporter(
                    isPresented: $scheduleViewModel.showFileImporter,
                    allowedContentTypes: [
                        UTType(filenameExtension: "xlsx") ?? .spreadsheet
                    ],
                    allowsMultipleSelection: false
                ) { result in
                    handleFileImport(result)
                }
        }
    }
    
    private func handleFileImport(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let fileURL = urls.first else {
                scheduleViewModel.errorMessage = "No file selected"
                return
            }
            
            scheduleViewModel.isLoading = true
            scheduleViewModel.errorMessage = nil
            scheduleViewModel.importedData.removeAll()
            
            guard fileURL.startAccessingSecurityScopedResource() else {
                scheduleViewModel.errorMessage = "Failed to access file. Please grant permission."
                scheduleViewModel.isLoading = false
                return
            }
            
            DispatchQueue.global(qos: .userInitiated).async {
                defer {
                    fileURL.stopAccessingSecurityScopedResource()
                }
                do {
                    guard fileURL.pathExtension.lowercased() == "xlsx" else {
                        DispatchQueue.main.async {
                            self.scheduleViewModel.errorMessage = "Unsupported file type. Please select a .xlsx file."
                            self.scheduleViewModel.isLoading = false
                        }
                        return
                    }

                    let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".xlsx")
                    try? FileManager.default.removeItem(at: tempURL)
                    try FileManager.default.copyItem(at: fileURL, to: tempURL)

                    guard let file = XLSXFile(filepath: tempURL.path) else {
                        DispatchQueue.main.async {
                            self.scheduleViewModel.errorMessage = "Failed to open XLSX file. Please ensure it's a valid Excel file."
                            self.scheduleViewModel.isLoading = false
                        }
                        return
                    }

                    let sharedStrings = try? file.parseSharedStrings()

                    var collectedRows: [String] = []
                    var parsedSchedules: [ScheduleModel] = []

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
                                    let columnIndex = self.getColumnIndex(fromColumn: String(columnPart))
                                    
                                    if columnIndex < 6 {
                                        var cellValue: String = ""
                                        
                                        if columnIndex == 2 || columnIndex == 3 {
                                            if let value = cell.value {
                                                let trimmedValue = value.trimmingCharacters(in: .whitespacesAndNewlines)
                                                
                                                if let decimalValue = Double(trimmedValue), self.isTimeDecimal(trimmedValue) {
                                                    cellValue = self.convertExcelTimeToFormattedString(decimalValue)
                                                } else {
                                                    if let sst = sharedStrings, let s = cell.stringValue(sst) {
                                                        let stringValue = s.trimmingCharacters(in: .whitespacesAndNewlines)
                                                        if let decimalValue = Double(stringValue), self.isTimeDecimal(stringValue) {
                                                            cellValue = self.convertExcelTimeToFormattedString(decimalValue)
                                                        } else {
                                                            cellValue = stringValue
                                                        }
                                                    } else {
                                                        cellValue = trimmedValue
                                                    }
                                                }
                                            } else if let sst = sharedStrings, let s = cell.stringValue(sst) {
                                                let trimmedValue = s.trimmingCharacters(in: .whitespacesAndNewlines)
                                                if let decimalValue = Double(trimmedValue), self.isTimeDecimal(trimmedValue) {
                                                    cellValue = self.convertExcelTimeToFormattedString(decimalValue)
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
                                    
                                    let instructorName = self.safeGetValue(rowValues, index: 0)
                                    let shiftString = self.safeGetValue(rowValues, index: 1)
                                    let startTime = self.safeGetValue(rowValues, index: 2)
                                    let endTime = self.safeGetValue(rowValues, index: 3)
                                    let weekdayTypeString = self.safeGetValue(rowValues, index: 4)
                                    let statusString = self.safeGetValue(rowValues, index: 5)
                                    
                                    let duration = self.calculateDuration(startTime: startTime, endTime: endTime)
                                    
                                    let shift = self.parseShift(shiftString)
                                    let weekdayType = self.parseDayType(weekdayTypeString)
                                    let status = self.parseScheduleStatus(statusString)
                                    
                                    let schedule = ScheduleModel(
                                        instructorName: instructorName,
                                        shift: shift,
                                        startTime: startTime,
                                        endTime: endTime,
                                        weekdayType: weekdayType,
                                        duration: duration,
                                        status: status
                                    )
                                    
                                    parsedSchedules.append(schedule)
                                }
                            }
                            print("Imported worksheet: \(name ?? " ") with \(rows.count) rows")
                        }
                    }

                    DispatchQueue.main.async {
                        self.scheduleViewModel.importedData = collectedRows
                        self.scheduleViewModel.appendImportedSchedules(parsedSchedules)
                        if parsedSchedules.isEmpty {
                            self.scheduleViewModel.errorMessage = "No data found in the Excel file"
                        } else {
                            let rowCount = parsedSchedules.count
                            let totalCount = self.scheduleViewModel.importedSchedules.count
                            self.scheduleViewModel.successMessage = "Successfully imported \(rowCount) row\(rowCount == 1 ? "" : "s"). Total: \(totalCount) schedule\(totalCount == 1 ? "" : "s")"
                            self.scheduleViewModel.showSuccessAlert = true
                        }
                        self.scheduleViewModel.isLoading = false
                    }
                } catch {
                    DispatchQueue.main.async {
                        self.scheduleViewModel.errorMessage = "Error reading Excel file: \(error.localizedDescription)"
                        self.scheduleViewModel.isLoading = false
                    }
                    print("Error reading Excel file: \(error)")
                }
            }
            
        case .failure(let error):
            scheduleViewModel.errorMessage = "Failed to import file: \(error.localizedDescription)"
            scheduleViewModel.isLoading = false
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
        if startTime == "--" || endTime == "--" {
            return "--"
        }
        
        guard let startMinutes = parseTimeToMinutes(startTime),
              let endMinutes = parseTimeToMinutes(endTime) else {
            return "--"
        }
        
        var durationMinutes = endMinutes - startMinutes
        
        if durationMinutes < 0 {
            durationMinutes += 24 * 60
        }
        
        let hours = durationMinutes / 60
        let minutes = durationMinutes % 60
        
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
        } else if lowercased.contains("evening") {
            return .Evening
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
        if lowercased.contains("completed") {
            return .Completed
        } else if lowercased.contains("assigned") || lowercased.contains("assinged") {
            return .Assinged
        } else if lowercased.contains("pending") || lowercased.contains("padding") {
            return .Padding
        }
        return .Padding
    }
}
    
