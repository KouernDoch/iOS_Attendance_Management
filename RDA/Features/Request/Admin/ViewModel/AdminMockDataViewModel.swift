import SwiftUI

class AdminMockDataViewModel: ObservableObject {
    @Published var overtimeList: [AdminOvertimeItem] = []
    @Published var overtimeDetail: AdminOvertimeItem? = nil
    
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
    static let shared = AdminMockDataViewModel()
    private var hasInitializedData = false
    
    init() {
        if !hasInitializedData {
            generateMockData()
            hasInitializedData = true
        }
    }
    
    
    private func generateMockData() {
        let names = [
            "N Chetra", "S Dara", "P Sreyna", "K Rith", "L Lina",
            "T Sovan", "C Vicheka", "H Dara", "M Sok", "S Phalla"
        ]
        
        let universities = [
            "RUPP", "ITC", "NUM", "BELTEI", "AUPP",
            "PAÑÑASASTRA", "ZAMAN", "Norton", "NIST", "UC"
        ]
        let instructorName = ["Kimson", "Sovanara", "Many", "Phallin"].randomElement()!
        
        
        for i in 0..<10 {
            let item = AdminOvertimeItem(
                overtimeID: UUID().uuidString,
                requestTime: formattedDate(daysAgo: 10 - i),
                startedTime: "08:00 AM",
                endedTime: "12:00 PM",
                objective: "System Maintenance \(i + 1)",
                duration: "\(Int.random(in: 2...4)) hours",
                status: [Status.pending, .approved, .rejected].randomElement()!,
                isWeekDay: Bool.random(),
                currentUser: CurrentUserOvertime(
                    fullName: names[i],
                    userInfo: UserInfoOT(
                        role: ["Admin", "Student", "Supervisor"].randomElement()!,
                        imageURL: "https://i.pravatar.cc/150?img=\(i + 1)",
                        university: universities[i]
                    )
                ),
                instructorStandbys: [
                    InstructorStandbyOvertime(
                        standbyInstructorID: UUID().uuidString,
                        dutyDate: formattedDate(daysAgo: 10 - i),
                        instructor: InstructorOvertime(name:  instructorName),
                        startTime: "08:00 AM",
                        endTime: "12:00 PM"
                    )
                ],
                className: "Class \(Int.random(in: 101...110))",
                createdAt: formattedDate(daysAgo: 10 - i),
                updatedAt: formattedDate(daysAgo: 10 - i)
            )
            overtimeList.append(item)
        }
    }
    
    
    func getData() -> AdminOvertimeResponse {
        let payload = AdminOvertimePayload(
            items: overtimeList,
            pagination: AdminOvertimePagination(
                totalElements: overtimeList.count,
                currentPage: 1,
                pageSize: overtimeList.count,
                totalPages: 1
            )
        )
        
        return AdminOvertimeResponse(
            message: "Success",
            status: "200",
            requestedTime: Date().formatted(.dateTime),
            payload: payload
        )
    }
    
    
    func getByOvertimeId(_ id: String) {
        isLoading = true
        errorMessage = nil
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            guard let self = self else { return }
            self.isLoading = false
            
            if let found = self.overtimeList.first(where: { $0.overtimeID == id }) {
                self.overtimeDetail = found
                print("✅ Mock: Found overtime \(id)")
            } else {
                self.overtimeDetail = nil
                self.errorMessage = "Overtime not found"
                print("❌ Mock: Overtime not found for \(id)")
            }
        }
    }
    
    func updateApproveStatus(id: String) {
        isLoading = true
        errorMessage = nil
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            guard let self = self else { return }
            self.isLoading = false
            
            if let index = self.overtimeList.firstIndex(where: { $0.overtimeID == id }) {
                // Update the status in the list
                var updatedItem = self.overtimeList[index]
                updatedItem.status = .approved
                self.overtimeList[index] = updatedItem
                
                // Update overtimeDetail if it's the same item
                if self.overtimeDetail?.overtimeID == id {
                    self.overtimeDetail = updatedItem
                }
                
                print("✅ Mock: Overtime \(id) approved successfully")
            } else {
                self.errorMessage = "Overtime not found"
                print("❌ Mock: Failed to approve - Overtime \(id) not found")
            }
        }
    }

    // Update to Rejected Status
    func updateRejectStatus(id: String) {
        isLoading = true
        errorMessage = nil
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            guard let self = self else { return }
            self.isLoading = false
            
            if let index = self.overtimeList.firstIndex(where: { $0.overtimeID == id }) {
                // Update the status in the list
                var updatedItem = self.overtimeList[index]
                updatedItem.status = .rejected
                self.overtimeList[index] = updatedItem
                
                // Update overtimeDetail if it's the same item
                if self.overtimeDetail?.overtimeID == id {
                    self.overtimeDetail = updatedItem
                }
                
                print("✅ Mock: Overtime \(id) rejected successfully")
            } else {
                self.errorMessage = "Overtime not found"
                print("❌ Mock: Failed to reject - Overtime \(id) not found")
            }
        }
    }

    // Update to Pending Status
    func updatePendingStatus(id: String) {
        isLoading = true
        errorMessage = nil
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            guard let self = self else { return }
            self.isLoading = false
            
            if let index = self.overtimeList.firstIndex(where: { $0.overtimeID == id }) {
                // Update the status in the list
                var updatedItem = self.overtimeList[index]
                updatedItem.status = .pending
                self.overtimeList[index] = updatedItem
                
                // Update overtimeDetail if it's the same item
                if self.overtimeDetail?.overtimeID == id {
                    self.overtimeDetail = updatedItem
                }
                
                print("✅ Mock: Overtime \(id) set to pending successfully")
            } else {
                self.errorMessage = "Overtime not found"
                print("❌ Mock: Failed to update - Overtime \(id) not found")
            }
        }
    }
    
    private func formattedDate(daysAgo: Int) -> String {
        let date = Calendar.current.date(byAdding: .day, value: -daysAgo, to: Date()) ?? Date()
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMM, yyyy"
        return formatter.string(from: date)
    }
}
