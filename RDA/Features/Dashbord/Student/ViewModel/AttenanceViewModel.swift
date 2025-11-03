import Foundation
class AttenanceStudentViewModel: ObservableObject{
    @Published var checkInTime: Date? = nil
    @Published var checkOutTime: Date? = nil
}
