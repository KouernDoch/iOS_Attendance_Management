import Foundation
class AttenanceModel: Identifiable{
    var id = UUID()
    var checkInTime: Date? = nil
    var checkOutTime: Date? = nil
    init(checkInTime: Date? = nil, checkOutTime: Date? = nil) {
        self.checkInTime = checkInTime
        self.checkOutTime = checkOutTime
    }
}
import Foundation

struct CheckinCheckoutModel: Codable {
    let message, status, requestedTime: String?
    let payload: CheckinCheckoutPayload?
}

struct CheckinCheckoutPayload: Codable {
    let attendanceID, checkIn, checkInStatus, checkOut: String?
    let checkOutStatus, dateStatus, createAt, updateAt: String?

    enum CodingKeys: String, CodingKey {
        case attendanceID = "attendanceId"
        case checkIn, checkInStatus, checkOut, checkOutStatus, dateStatus, createAt, updateAt
    }
}
