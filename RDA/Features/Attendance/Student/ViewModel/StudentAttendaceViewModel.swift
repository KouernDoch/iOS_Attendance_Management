//
//  StudentAttendaceViewModel.swift
//  RDA
//
//  Created by sovanara  on 30/10/25.
//


import Foundation
import SwiftUI

    @MainActor
class StudentAttendanceViewModel: ObservableObject {
    
    @Published var data : StudentAttendanceResponse?
    @Published var studentPayload: StudentPayload?

    
    @Published var selectedFilters: Set<AttendanceStatus> = []
    @Published var filteredAttendanceData: [StudentAttendanceResponse] = []
    
    @Published var errorMessage : String?

    
    func ownAttendance() async {
        do {
            let response = try await AttendanceService.shared.getOwnAttendance()
            data = response
            studentPayload = response.payload
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    
    let filterOptions: [AttendanceStatus] = [.checkIn, .lateCheckIn, .permission, .missCheckIn]
    
    
    
    
    
    init() { }
        
    func toggleFilter(_ status: AttendanceStatus) {
        if selectedFilters.contains(status) {
            selectedFilters.remove(status)
        } else {
            selectedFilters.insert(status)
        }
    }
        
    func isFilterSelected(_ status: AttendanceStatus) -> Bool {
        return selectedFilters.contains(status)
    }
}

extension StudentAttendanceViewModel {
    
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
    
}
