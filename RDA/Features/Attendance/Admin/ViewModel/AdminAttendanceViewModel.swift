import SwiftUI
import Foundation

@MainActor
class AdminAttendanceViewModel: ObservableObject {
    
    @Published var data: AdminAttendanceResponse?
    @Published var adminPayload: AdminPayload?
    @Published var errorMessage: String?
    @Published var searchText: String = ""
    @Published var selectedMonth: String?
    @Published var isLoading: Bool = false
    
    @Published var selectedFilters: Set<AttendanceStatus> = []
    @Published var filteredAttendanceData: [AdminAttendanceItem] = []
    
    @Published var isProcessingAction = false
    @Published var actionError: String?
    @Published var actionSuccessMessage: String?
    
    private let alertManager = NativeAlertManager.shared
    
    init() {}
    
    func allAttendance() async {
        do {
            let response = try await AttendanceService.shared.getAllAttendance()
            data = response
            adminPayload = response.payload
            applyLocalFilters()
        } catch {
            errorMessage = error.localizedDescription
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
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func showCheckInConfirmation(userId: String, attendanceID: String) {
        alertManager.showConfirmation(
            title: "Confirm Check-In",
            message: "Are you sure you want to mark this user as checked in?",
            confirmTitle: "Yes, Check In",
            cancelTitle: "Cancel",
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
            title: "Confirm Check-Out",
            message: "Are you sure you want to mark this user as checked out?",
            confirmTitle: "Yes, Check Out",
            cancelTitle: "Cancel",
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
                title: "Success",
                message: response.error ?? "Check-in updated successfully",
                buttonTitle: "OK"
            )
            
            await allAttendance()
        } catch {
            actionError = error.localizedDescription
            alertManager.showError(
                title: "Check-In Failed",
                message: error.localizedDescription,
                buttonTitle: "OK"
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
                title: "Success",
                message: response.error ?? "Check-out updated successfully",
                buttonTitle: "OK"
            )
            
            await allAttendance()
        } catch {
            actionError = error.localizedDescription
            alertManager.showError(
                title: "Check-Out Failed",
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
