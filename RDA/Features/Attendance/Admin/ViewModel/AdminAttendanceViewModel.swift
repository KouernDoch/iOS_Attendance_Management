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
    
    @Published var selectedFilters: Set<AttendanceStatus> = []
    @Published var filteredAttendanceData: [AdminAttendanceModel] = []
    @Published var searchText: String = ""
    
    private var sampleAttendanceData: [AdminAttendanceModel] = [
        AdminAttendanceModel(fullName: "Moeurn Sovanara", date: Date(), checkInTime: "07:40", checkOutTime: "17:00", status: .checkIn, isPermissionApproved: false),
        AdminAttendanceModel(fullName: "Nhanh Kimson",date: Calendar.current.date(byAdding: .day, value: 0, to: Date()) ?? Date(), checkInTime: "09:15", checkOutTime: "17:30", status: .lateCheckIn, isPermissionApproved: false),
        AdminAttendanceModel(fullName: "Y MengSea",date: Calendar.current.date(byAdding: .day, value: -2, to: Date()) ?? Date(), checkInTime: "00:00", checkOutTime: "00:00", status: .permission, isPermissionApproved: true),
        AdminAttendanceModel(fullName: "Sou Phallin",date: Calendar.current.date(byAdding: .day, value: -3, to: Date()) ?? Date(), checkInTime: "08:30", checkOutTime: "17:00", status: .checkIn, isPermissionApproved: false),
        AdminAttendanceModel(fullName: "Eang Kimlong",date: Calendar.current.date(byAdding: .day, value: -4, to: Date()) ?? Date(), checkInTime: "00:00", checkOutTime: "00:00", status: .missCheckIn, isPermissionApproved: false),
        AdminAttendanceModel(fullName: "Norn So Chetra",date: Calendar.current.date(byAdding: .day, value: -5, to: Date()) ?? Date(), checkInTime: "07:30", checkOutTime: "16:30", status: .checkIn, isPermissionApproved: false),
        AdminAttendanceModel(fullName: "San Simaneth",date: Calendar.current.date(byAdding: .day, value: -6, to: Date()) ?? Date(), checkInTime: "11:00", checkOutTime: "16:45", status: .lateCheckIn, isPermissionApproved: false),
        AdminAttendanceModel(fullName: "Tun SengNgoun",date: Calendar.current.date(byAdding: .day, value: -6, to: Date()) ?? Date(), checkInTime: "00:00", checkOutTime: "00:00", status: .missCheckOut, isPermissionApproved: false)

    ]
    
    let filterOptions: [AttendanceStatus] = [.checkIn, .lateCheckIn, .permission, .missCheckIn]
    
    init() {
        updateFilteredData()
    }
        
    func toggleFilter(_ status: AttendanceStatus) {
        if selectedFilters.contains(status) {
            selectedFilters.remove(status)
        } else {
            selectedFilters.insert(status)
        }
        updateFilteredData()
    }
        
    func isFilterSelected(_ status: AttendanceStatus) -> Bool {
        return selectedFilters.contains(status)
    }
    
    
    func updateSearchText(_ text: String) {
        searchText = text
        updateFilteredData()
    }
        
    private func updateFilteredData() {
        var filteredData = sampleAttendanceData
        
        if !selectedFilters.isEmpty {
            filteredData = sampleAttendanceData.filter { attendance in
                for selectedFilter in selectedFilters {
                    if matchesFilter(attendance, filter: selectedFilter) {
                        return true
                    }
                }
                return false
            }
        }
        
        if !searchText.isEmpty {
            let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            filteredData = filteredData.filter { attendance in
                attendance.fullName.lowercased().contains(query)
            }
        }
        filteredAttendanceData = filteredData
    }
    
    private func matchesFilter(_ attendance: AdminAttendanceModel, filter: AttendanceStatus) -> Bool {
        switch filter {
        case .checkIn:
            return attendance.checkInStatus == .checkIn && attendance.checkOutStatus == .checkOut
        case .lateCheckIn :
            return attendance.checkInStatus == .lateCheckIn || attendance.checkOutStatus == .earlyCheckOut
        case .permission:
            return attendance.checkInStatus == .permission || attendance.checkOutStatus == .permission
        case .missCheckIn:
            return attendance.checkInStatus == .missCheckIn || attendance.checkOutStatus == .missCheckOut
        default:
            return false
        }
    }
    
    func updateCheckInTime(for attendanceId: UUID, to time: String) {
        if let index = sampleAttendanceData.firstIndex(where: { $0.id == attendanceId }) {
            sampleAttendanceData[index].checkInTime = time
            updateFilteredData()
        }
    }
    
    func updateCheckOutTime(for attendanceId: UUID, to time: String) {
        if let index = sampleAttendanceData.firstIndex(where: { $0.id == attendanceId }) {
            sampleAttendanceData[index].checkOutTime = time
            updateFilteredData()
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
