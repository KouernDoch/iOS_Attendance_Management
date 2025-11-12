//
//  AttendanceModel.swift
//  RDA
//
//  Created by sovanara  on 10/11/25.
//
import Foundation
import SwiftUI

struct AttendanceModel: Codable, Identifiable {
    var id: String { attendanceId }
    var attendanceId: String
    var checkIn: String
    var checkInStatus: AttendanceStatus
    var checkOut: String
    var checkOutStatus: AttendanceStatus
    var dateStatus: String
    var date: Date
    
    enum CodingKeys: String, CodingKey {
        case attendanceId
        case checkIn
        case checkInStatus
        case checkOut
        case checkOutStatus
        case dateStatus
        case date = "createAt"
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        attendanceId = try container.decode(String.self, forKey: .attendanceId)
        checkIn = try container.decode(String.self, forKey: .checkIn)
        checkOut = try container.decode(String.self, forKey: .checkOut)
        dateStatus = try container.decode(String.self, forKey: .dateStatus)
        
        // Decode status enums
        if let checkInStatusString = try? container.decode(String.self, forKey: .checkInStatus) {
            let normalizedStatus = AttendanceModel.normalizeStatusString(checkInStatusString)
            checkInStatus = AttendanceStatus(rawValue: normalizedStatus) ?? .missCheckIn
        } else {
            checkInStatus = try container.decode(AttendanceStatus.self, forKey: .checkInStatus)
        }
        
        if let checkOutStatusString = try? container.decode(String.self, forKey: .checkOutStatus) {
            let normalizedStatus = AttendanceModel.normalizeStatusString(checkOutStatusString)
            checkOutStatus = AttendanceStatus(rawValue: normalizedStatus) ?? .missCheckOut
        } else {
            checkOutStatus = try container.decode(AttendanceStatus.self, forKey: .checkOutStatus)
        }
        
        // Decode date from string
        let dateString = try container.decode(String.self, forKey: .date)
        let dateFormatter = ISO8601DateFormatter()
        dateFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        
        if let parsedDate = dateFormatter.date(from: dateString) {
            date = parsedDate
        } else {
            dateFormatter.formatOptions = [.withInternetDateTime]
            if let parsedDate = dateFormatter.date(from: dateString) {
                date = parsedDate
            } else {
                let customFormatter = DateFormatter()
                customFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
                customFormatter.locale = Locale(identifier: "en_US_POSIX")
                date = customFormatter.date(from: dateString) ?? Date()
            }
        }
    }
    
    private static func normalizeStatusString(_ status: String) -> String {
        // Convert snake_case to camelCase if needed
        let parts = status.split(separator: "_")
        guard parts.count > 0 else { return status }
        
        var result = String(parts[0])
        for i in 1..<parts.count {
            let part = parts[i]
            if !part.isEmpty {
                result += part.prefix(1).uppercased() + part.dropFirst()
            }
        }
        return result
    }
        
}

extension AttendanceModel {
    init(
        date: Date,
        checkIn: String,
        checkInStatus: AttendanceStatus,
        checkOut: String,
        checkOutStatus: AttendanceStatus,
        attendanceId: String = UUID().uuidString,
        dateStatus: String = "WEEKDAY"
    ) {
        self.attendanceId = attendanceId
        self.checkIn = checkIn
        self.checkInStatus = checkInStatus
        self.checkOut = checkOut
        self.checkOutStatus = checkOutStatus
        self.dateStatus = dateStatus
        self.date = date
    }
}


