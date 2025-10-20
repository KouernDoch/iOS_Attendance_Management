//
//  AttendanceViewModel.swift
//  RDA
//
//  Created by sovanara  on 15/10/25.
//

import Foundation
import SwiftUI

@MainActor
class AttendanceViewModel: ObservableObject {
    
    // published
    @Published var selectedFilters: Set<AttendanceStatus> = []
    @Published var filteredAttendanceData: [AttendanceRecord] = []
    @Published var searchText: String = ""
    
    // private
    private let sampleAttendanceData: [AttendanceRecord] = [
        AttendanceRecord(date: Date(), checkInTime: "07:40", checkOutTime: "17:00", status: .checkIn, isPermissionApproved: false),
        AttendanceRecord(date: Calendar.current.date(byAdding: .day, value: 0, to: Date()) ?? Date(), checkInTime: "09:15", checkOutTime: "17:30", status: .lateCheckIn, isPermissionApproved: false),
        AttendanceRecord(date: Calendar.current.date(byAdding: .day, value: -2, to: Date()) ?? Date(), checkInTime: "00:00", checkOutTime: "00:00", status: .permission, isPermissionApproved: true),
        AttendanceRecord(date: Calendar.current.date(byAdding: .day, value: -3, to: Date()) ?? Date(), checkInTime: "08:30", checkOutTime: "17:00", status: .checkIn, isPermissionApproved: false),
        AttendanceRecord(date: Calendar.current.date(byAdding: .day, value: -4, to: Date()) ?? Date(), checkInTime: "00:00", checkOutTime: "00:00", status: .missCheckIn, isPermissionApproved: false),
        AttendanceRecord(date: Calendar.current.date(byAdding: .day, value: -5, to: Date()) ?? Date(), checkInTime: "07:30", checkOutTime: "16:30", status: .checkIn, isPermissionApproved: false),
        AttendanceRecord(date: Calendar.current.date(byAdding: .day, value: -6, to: Date()) ?? Date(), checkInTime: "11:00", checkOutTime: "16:45", status: .lateCheckIn, isPermissionApproved: false)
    ]
    
    // filter option
    let filterOptions: [AttendanceStatus] = [.checkIn, .lateCheckIn, .permission, .missCheckIn]
    
    // init for filter
    init() {
        updateFilteredData()
    }
    
    //All Public Methods
    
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
    
    
    // All Private Method
    
    private func updateFilteredData() {
        var filteredData = sampleAttendanceData
        
        // Apply filter logic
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
            filteredData = filteredData.filter { attendance in
                // Add search logic here if needed
                return true
            }
        }
        
        filteredAttendanceData = filteredData
    }
    
    private func matchesFilter(_ attendance: AttendanceRecord, filter: AttendanceStatus) -> Bool {
        switch filter {
        case .checkIn:  // On Time - both check-in and check-out on time
            return attendance.checkInStatus == .checkIn && attendance.checkOutStatus == .checkOut
        case .lateCheckIn:  // Late - late check-in or early check-out
            return attendance.checkInStatus == .lateCheckIn || attendance.checkOutStatus == .earlyCheckOut
        case .permission:  // Permission - any permission status
            return attendance.checkInStatus == .permission || attendance.checkOutStatus == .permission
        case .missCheckIn:  // Miss Check - any miss status
            return attendance.checkInStatus == .missCheckIn || attendance.checkOutStatus == .missCheckOut
        default:
            return false
        }
    }
}

// Add extension for Formar Date and Time
extension AttendanceViewModel {
    
    func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMM yyyy"
        return formatter.string(from: date)
    }
    
    // format AM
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
    
    // format PM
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
    
    // add AM or PM when time Empty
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
