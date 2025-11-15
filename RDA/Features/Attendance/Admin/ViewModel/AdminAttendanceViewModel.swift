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
    
    @Published var data : AdminAttendanceResponse?
    @Published var adminPayload: AdminPayload?
    
    @Published var errorMessage : String?
    
    
    @Published var selectedFilters: Set<AttendanceStatus> = []
    @Published var filteredAttendanceData: [AdminAttendanceResponse] = []
    @Published var searchText: String = ""
    
    private var sampleAttendanceData: [AdminAttendanceResponse] = [
        
    ]
        
    
    func allAttendance() async {
        do{
            let response = try await AttendanceService.shared.getAllAttendance()
            data = response
            adminPayload = response.payload
            print("Data Nov Nis :", adminPayload ?? "Kmean Data Te ")
        } catch {
            errorMessage = error.localizedDescription
            print("Fetch min ban te :", error.localizedDescription)
        }
    }
    
        
    
    let filterOptions: [AttendanceStatus] = [.checkIn, .lateCheckIn, .permission, .missCheckIn]
    
    init() {
//        updateFilteredData()
    }
        
    func toggleFilter(_ status: AttendanceStatus) {
        if selectedFilters.contains(status) {
            selectedFilters.remove(status)
        } else {
            selectedFilters.insert(status)
        }
//        updateFilteredData()
    }
        
    func isFilterSelected(_ status: AttendanceStatus) -> Bool {
        return selectedFilters.contains(status)
    }
    
    
    func updateSearchText(_ text: String) {
        searchText = text
//        updateFilteredData()
    }
        
//    private func updateFilteredData() {
//        var filteredData = 
//        
//        if !selectedFilters.isEmpty {
//            filteredData = sampleAttendanceData.filter { attendance in
//                for selectedFilter in selectedFilters {
//                    if matchesFilter(attendance, filter: selectedFilter) {
//                        return true
//                    }
//                }
//                return false
//            }
//        }
//        
//        if !searchText.isEmpty {
//            let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
//            filteredData = filteredData.filter { attendance in
//                attendance.user.lowercased().contains(query)
//            }
//        }
//        filteredAttendanceData = filteredData
//    }
    
//    private func matchesFilter(_ attendance: AdminAttendanceResponse, filter: AttendanceStatus) -> Bool {
//        switch filter {
//        case .checkIn:
//            return attendance.checkInStatus == .checkIn && attendance.checkOutStatus == .checkOut
//        case .lateCheckIn :
//            return attendance.checkInStatus == .lateCheckIn || attendance.checkOutStatus == .earlyCheckOut
//        case .permission:
//            return attendance.checkInStatus == .permission || attendance.checkOutStatus == .permission
//        case .missCheckIn:
//            return attendance.checkInStatus == .missCheckIn || attendance.checkOutStatus == .missCheckOut
//        default:
//            return false
//        }
//    }
    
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
        }
    }
}

extension AdminAttendanceViewModel {
    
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
    
    func formatTimeString(_ timeString: String) -> String {
        if timeString == "00:00" {
            return "00:00"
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
