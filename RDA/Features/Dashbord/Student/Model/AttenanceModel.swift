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
