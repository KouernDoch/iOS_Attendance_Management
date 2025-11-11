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
    
    @Published var data : StaffAttendanceResponse?
    @Published var staffPayload: StaffPayload?
    
    @Published var errorMessage : String?
    
    @Published var selectedFilters: Set<AttendanceStatus> = []
    @Published var filteredAttendanceData: [StaffAttendanceResponse] = []
        
    func ownStaffAttendance() async {
        do {
            let response = try await AttendanceService.shared.getOwnStaffAttendance()
            data = response
            staffPayload = response.payload
            print("staff data :",staffPayload ?? "no data")
        } catch {
            errorMessage = error.localizedDescription
            print("error fetching data attendance for staff:", error.localizedDescription)
        }
    }
    

    
    
//    func checkOut(fullName: String) async {
//        let formatter = DateFormatter()
//        formatter.dateFormat = "HH:mm"
//        let currentTime = formatter.string(from: Date())
//        
//        if let index = sampleAttendanceData.firstIndex(where: {
//            Calendar.current.isDate($0.date, inSameDayAs: Date()) &&
//            $0.fullName == fullName &&
//            $0.status == .checkIn
//        }) {
//            sampleAttendanceData[index].checkOutTime = currentTime
//            sampleAttendanceData[index].status = .checkOut
//        } else {
//            let newRecord = StaffAttendanceModel(
//                fullName: fullName,
//                date: Date(),
//                checkInTime: "00:00",
//                checkOutTime: currentTime,
//                status: .checkOut,
//                isPermissionApproved: false
//            )
//            sampleAttendanceData.insert(newRecord, at: 0)
//        }
//        
////        updateFilteredData()
//    }
    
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
    
        
    
//    private func matchesFilter(_ attendance: StaffAttendanceModel, filter: AttendanceStatus) -> Bool {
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
    
//    func updateCheckInTime(for attendanceId: UUID, to time: String) {
//        if let index = sampleAttendanceData.firstIndex(where: { $0.id == attendanceId }) {
//            sampleAttendanceData[index].checkInTime = time
//        }
//    }
    
//    func updateCheckOutTime(for attendanceId: UUID, to time: String) {
//        if let index = sampleAttendanceData.firstIndex(where: { $0.id == attendanceId }) {
//            sampleAttendanceData[index].checkOutTime = time
//            updateFilteredData()
//        }
//    }
}

extension StaffAttendaceViewModel {
    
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


