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
    
    @Published var selectedFilters: Set<AttendanceStatus> = []
    @Published var filteredAttendanceData: [StudentAttendanceModel] = []
    
    private var sampleAttendanceData: [StudentAttendanceModel] = [
        StudentAttendanceModel(fullName: "Moeurn Sovanara", date: Date(), checkInTime: "07:40", checkOutTime: "17:00", status: .checkIn, isPermissionApproved: false),
        StudentAttendanceModel(fullName: "Nhanh Kimson",date: Calendar.current.date(byAdding: .day, value: 0, to: Date()) ?? Date(), checkInTime: "09:15", checkOutTime: "17:30", status: .lateCheckIn, isPermissionApproved: false),
        StudentAttendanceModel(fullName: "Y MengSea",date: Calendar.current.date(byAdding: .day, value: -2, to: Date()) ?? Date(), checkInTime: "00:00", checkOutTime: "00:00", status: .permission, isPermissionApproved: true),
        StudentAttendanceModel(fullName: "Sou Phallin",date: Calendar.current.date(byAdding: .day, value: -3, to: Date()) ?? Date(), checkInTime: "08:30", checkOutTime: "17:00", status: .checkIn, isPermissionApproved: false),
        StudentAttendanceModel(fullName: "Eang Kimlong",date: Calendar.current.date(byAdding: .day, value: -4, to: Date()) ?? Date(), checkInTime: "00:00", checkOutTime: "00:00", status: .missCheckIn, isPermissionApproved: true),
        StudentAttendanceModel(fullName: "Norn So Chetra",date: Calendar.current.date(byAdding: .day, value: -5, to: Date()) ?? Date(), checkInTime: "07:30", checkOutTime: "16:30", status: .checkIn, isPermissionApproved: false),
        StudentAttendanceModel(fullName: "San Simaneth",date: Calendar.current.date(byAdding: .day, value: -6, to: Date()) ?? Date(), checkInTime: "11:00", checkOutTime: "16:45", status: .lateCheckIn, isPermissionApproved: false)
    ]
    
    
    private let attendanceKey = "staffAttendanceData"

    func saveToLocalStorage() {
        do {
            let encoder = JSONEncoder()
            let data = try encoder.encode(sampleAttendanceData)
            UserDefaults.standard.set(data, forKey: attendanceKey)
        } catch {
            print("Failed to save attendance data:", error)
        }
    }

    func loadFromLocalStorage() {
        if let data = UserDefaults.standard.data(forKey: attendanceKey) {
            do {
                let decoder = JSONDecoder()
                sampleAttendanceData = try decoder.decode([StudentAttendanceModel].self, from: data)
                updateFilteredData()
            } catch {
                print("Failed to load attendance data:", error)
            }
        }
    }
    
    
    func checkIn(fullName: String) async {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        let currentTime = formatter.string(from: Date())
        
        let newRecord = StudentAttendanceModel(
            fullName: fullName,
            date: Date(),
            checkInTime: currentTime,
            checkOutTime: "00:00",
            status: .checkIn,
            isPermissionApproved: false
        )
        
        sampleAttendanceData.insert(newRecord, at: 0)
        updateFilteredData()
        saveToLocalStorage()
    }
    
    
    func checkOut(fullName: String) async {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        let currentTime = formatter.string(from: Date())
        
        if let index = sampleAttendanceData.firstIndex(where: {
            Calendar.current.isDate($0.date, inSameDayAs: Date()) &&
            $0.fullName == fullName &&
            $0.status == .checkIn
        }) {
            sampleAttendanceData[index].checkOutTime = currentTime
            sampleAttendanceData[index].status = .checkOut
        } else {
            let newRecord = StudentAttendanceModel(
                fullName: fullName,
                date: Date(),
                checkInTime: "00:00",
                checkOutTime: currentTime,
                status: .checkOut,
                isPermissionApproved: false
            )
            sampleAttendanceData.insert(newRecord, at: 0)
        }
        
        updateFilteredData()
        saveToLocalStorage()
    }

    let filterOptions: [AttendanceStatus] = [.checkIn, .lateCheckIn, .permission, .missCheckIn]
    
    init() {
        updateFilteredData()
        loadFromLocalStorage()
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
        filteredAttendanceData = filteredData
    }
    
    private func matchesFilter(_ attendance: StudentAttendanceModel, filter: AttendanceStatus) -> Bool {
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
