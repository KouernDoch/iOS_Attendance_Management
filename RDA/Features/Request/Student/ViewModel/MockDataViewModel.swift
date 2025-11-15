//import Foundation
//
//class MockDataViewModel: ObservableObject {
//    
//    static let shared = MockDataViewModel() 
//    @Published var permissionList: [Item] = []
//    @Published var leaveList: [Item] = []
//    @Published var overtimeList: [PayloadItem] = []
//    
//    @Published var permissionDetail: PermissionDetail?
//    @Published var leaveDetail: PermissionDetail?
//    @Published var overtimeDetail: PayloadItem?
//    
//    @Published var errorMessage: String?
//    @Published var isLoading: Bool = false
//    
//    
//    private var hasInitializedData = false
//    
//    init() {
//        
//        if !hasInitializedData {
//            generateMockPermissions()
//            generateMockLeaves()
//            generateMockOvertime()
//            hasInitializedData = true
//        }
//    }
//    
//    
//    private func generateMockPermissions() {
//        for i in 1...10 {
//            let user = AppUser(
//                userID: UUID().uuidString,
//                fullName: "User \(i)",
//                email: "user\(i)@example.com",
//                userInfo: UserInfor(role: "Student", imageURL: "", university: "RUPP")
//                
//            )
//            
//            let adminResponse = i % 2 == 0 ? AdminResponseDTO(responseDialog: "Approved by Admin \(i)") : nil
//            
//            let newItem = Item(
//                permissionID: UUID().uuidString,
//                appUser: user,
//                categoryType: ["Leave Early", "LATE", "Go Outside"].randomElement()!,
//                requestDate: "2025-10-\(String(format: "%02d", i))",
//                requestTime: i % 2 == 0 ? "14:00" : nil,
//                shift: ["MORNING", "AFTERNOON", "NIGHT"].randomElement()!,
//                reason: "Reason \(i) — Personal or urgent matter.",
//                status: [Status.pending, .approved, .rejected].randomElement()!,
//                createdAt: "2025-10-01T09:00:00Z",
//                updatedAt: "2025-10-30T09:00:00Z",
//                adminResponseDTO: adminResponse
//            )
//            
//            permissionList.append(newItem)
//        }
//    }
//    
//    private func generateMockLeaves() {
//        for i in 1...10 {
//            let user = AppUser(
//                userID: UUID().uuidString,
//                fullName: "User \(i)",
//                email: "user\(i)@example.com",
//                userInfo: UserInfor(role: "Student", imageURL: "", university: "RUPP")
//            )
//            
//            let adminResponse = i % 2 == 0 ? AdminResponseDTO(responseDialog: "Approved by Admin \(i)") : nil
//            
//            let newItem = Item(
//                permissionID: UUID().uuidString,
//                appUser: user,
//                categoryType: ["Special Leave", "Annual Leave", "Sick Leave"].randomElement()!,
//                requestDate: "2025-10-\(String(format: "%02d", i))",
//                requestTime: i % 2 == 0 ? "14:00" : nil,
//                shift: ["MORNING", "AFTERNOON", "NIGHT"].randomElement()!,
//                reason: "Reason \(i) — Health or family matters.",
//                status: [Status.pending, .approved, .rejected].randomElement()!,
//                createdAt: "2025-10-01T09:00:00Z",
//                updatedAt: "2025-10-30T09:00:00Z",
//                adminResponseDTO: adminResponse
//            )
//            
//            leaveList.append(newItem)
//        }
//    }
//    let className : [String] = ["PVH","BTB","KPS", "PP", "SR"]
//    
//    private func generateMockOvertime() {
//        for i in 1...10 {
//            let startHour = Int.random(in: 17...19)
//            let endHour = startHour + Int.random(in: 1...3)
//            
//            let startedTime = EdTime(hour: startHour, minute: 0, second: 0, nano: 0)
//            let endedTime = EdTime(hour: endHour, minute: 0, second: 0, nano: 0)
//            
//            let user = CurrentUserInfo(
//                userID: UUID().uuidString,
//                fullName: "Employee \(i)",
//                email: "employee\(i)@company.com",
//                userInfo: UserInfoOvertime(
//                    role: "Student",
//                    imageURL: "", 
//                    university: className.randomElement()!
//                ),
//                createdAt: "2025-10-01T09:00:00Z",
//                updatedAt: "2025-10-30T09:00:00Z"
//            )
//            
//            let newOvertime = PayloadItem(
//                overtimeID: UUID().uuidString,
//                requestTime: "2025-10-\(String(format: "%02d", i))",
//                startedTime: startedTime,
//                endedTime: endedTime,
//                objective: "Finish project module \(i)",
//                duration: "\(endHour - startHour) hours",
//                status: [Status.pending, .approved, .rejected].randomElement()!,
//                isWeekDay: Bool.random(),
//                rejectionReason: i % 3 == 0 ? "Overtime not required on this day" : "",
//                currentUser: user,
//                createdAt: "2025-10-01T09:00:00Z",
//                updatedAt: "2025-10-30T09:00:00Z"
//            )
//            
//            overtimeList.append(newOvertime)
//        }
//    }
//    
//    
//    
//    func addPermission(_ item: Item) {
//        permissionList.insert(item, at: 0)
//        print("✅ Mock: Added permission. Total count: \(permissionList.count)")
//    }
//    
//    func deletePermission(by id: String) {
//        permissionList.removeAll { $0.permissionID == id }
//        print("✅ Mock: Deleted permission \(id). Total count: \(permissionList.count)")
//    }
//    
//    
//    func addLeave(_ item: Item) {
//        leaveList.insert(item, at: 0)
//        print("✅ Mock: Added leave. Total count: \(leaveList.count)")
//    }
//    
//    func deleteLeave(by id: String) {
//        leaveList.removeAll { $0.permissionID == id }
//        print("✅ Mock: Deleted leave \(id). Total count: \(leaveList.count)")
//    }
//    
//    
//    func addOvertime(_ item: PayloadItem) {
//        overtimeList.insert(item, at: 0)
//        print("✅ Mock: Added overtime. Total count: \(overtimeList.count)")
//    }
//    
//    func deleteOvertime(by id: String) {
//        overtimeList.removeAll { $0.overtimeID == id }
//        print("✅ Mock: Deleted overtime \(id). Total count: \(overtimeList.count)")
//    }
//    
//   
//    func updatePermission(by id: String, with newItem: Item) {
//        if let index = permissionList.firstIndex(where: { $0.permissionID == id }) {
//            permissionList[index] = newItem
//            print("✅ Mock: Updated permission \(id).")
//        } else {
//            print("⚠️ Mock: Permission with ID \(id) not found.")
//        }
//    }
//
//    func updateLeave(by id: String, with newItem: Item) {
//        if let index = leaveList.firstIndex(where: { $0.permissionID == id }) {
//            leaveList[index] = newItem
//            print("✅ Mock: Updated leave \(id).")
//        } else {
//            print("⚠️ Mock: Leave with ID \(id) not found.")
//        }
//    }
//
//    func updateOvertime(by id: String, with newItem: PayloadItem) {
//        if let index = overtimeList.firstIndex(where: { $0.overtimeID == id }) {
//            overtimeList[index] = newItem
//            print("✅ Mock: Updated overtime \(id).")
//        } else {
//            print("⚠️ Mock: Overtime with ID \(id) not found.")
//        }
//    }
//
//    
//    func getPermissionById(_ id: String) {
//        isLoading = true
//        errorMessage = nil
//        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
//            guard let self = self else { return }
//            self.isLoading = false
//            if let found = self.permissionList.first(where: { $0.permissionID == id }) {
//                self.permissionDetail = PermissionDetail(
//                    permissionID: found.permissionID,
//                    appUser: found.appUser,
//                    categoryType: found.categoryType,
//                    requestDate: found.requestDate,
//                    requestTime: found.requestTime ?? "N/A",
//                    shift: found.shift,
//                    reason: found.reason,
//                    status: found.status,
//                    createdAt: found.createdAt,
//                    updatedAt: found.updatedAt
//                )
//                print("✅ Mock: Found permission \(id)")
//            } else {
//                self.permissionDetail = nil
//                self.errorMessage = "Permission not found"
//                print("❌ Mock: Permission not found for \(id)")
//            }
//        }
//    }
//
//    func getLeaveById(_ id: String) {
//        isLoading = true
//        errorMessage = nil
//        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
//            guard let self = self else { return }
//            self.isLoading = false
//            if let found = self.leaveList.first(where: { $0.permissionID == id }) {
//                self.leaveDetail = PermissionDetail(
//                    permissionID: found.permissionID,
//                    appUser: found.appUser,
//                    categoryType: found.categoryType,
//                    requestDate: found.requestDate,
//                    requestTime: found.requestTime ?? "N/A",
//                    shift: found.shift,
//                    reason: found.reason,
//                    status: found.status,
//                    createdAt: found.createdAt,
//                    updatedAt: found.updatedAt
//                )
//                print("✅ Mock: Found leave \(id)")
//            } else {
//                self.leaveDetail = nil
//                self.errorMessage = "Leave not found"
//                print("❌ Mock: Leave not found for \(id)")
//            }
//        }
//    }
//
//    func getOvertimeById(_ id: String) {
//        isLoading = true
//        errorMessage = nil
//        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
//            guard let self = self else { return }
//            self.isLoading = false
//            if let found = self.overtimeList.first(where: { $0.overtimeID == id }) {
//                self.overtimeDetail = found
//                print("✅ Mock: Found overtime \(id)")
//            } else {
//                self.overtimeDetail = nil
//                self.errorMessage = "Overtime not found"
//                print("❌ Mock: Overtime not found for \(id)")
//            }
//        }
//    }
//    
//    
//    func updatePermissionStatus(id: String, newStatus: Status) {
//        isLoading = true
//        errorMessage = nil
//        
//        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
//            guard let self = self else { return }
//            self.isLoading = false
//            
//            if let index = self.permissionList.firstIndex(where: { $0.permissionID == id }) {
//                var updatedItem = self.permissionList[index]
//                updatedItem.status = newStatus
//                self.permissionList[index] = updatedItem
//                
//                // Update detail if it's the same item
//                if self.permissionDetail?.permissionID == id {
//                    self.permissionDetail?.status = newStatus
//                }
//                
//                print("✅ Mock: Permission \(id) status updated to \(newStatus.rawValue)")
//            } else {
//                self.errorMessage = "Permission not found"
//                print("❌ Mock: Failed to update - Permission \(id) not found")
//            }
//        }
//    }
//
//    func approvePermission(id: String) {
//        objectWillChange.send()
//        updatePermissionStatus(id: id, newStatus: .approved)
//    }
//
//    func rejectPermission(id: String) {
//        objectWillChange.send()
//        updatePermissionStatus(id: id, newStatus: .rejected)
//    }
//
//    func pendingPermission(id: String) {
//        objectWillChange.send()
//        updatePermissionStatus(id: id, newStatus: .pending)
//    }
//
//    
//    func updateLeaveStatus(id: String, newStatus: Status) {
//        isLoading = true
//        errorMessage = nil
//        
//        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
//            guard let self = self else { return }
//            self.isLoading = false
//            
//            if let index = self.leaveList.firstIndex(where: { $0.permissionID == id }) {
//                var updatedItem = self.leaveList[index]
//                updatedItem.status = newStatus
//                self.leaveList[index] = updatedItem
//                
//                // Update detail if it's the same item
//                if self.leaveDetail?.permissionID == id {
//                    self.leaveDetail?.status = newStatus
//                }
//                
//                print("✅ Mock: Leave \(id) status updated to \(newStatus.rawValue)")
//            } else {
//                self.errorMessage = "Leave not found"
//                print("❌ Mock: Failed to update - Leave \(id) not found")
//            }
//        }
//    }
//
//    func approveLeave(id: String) {
//        updateLeaveStatus(id: id, newStatus: .approved)
//    }
//
//    func rejectLeave(id: String) {
//        updateLeaveStatus(id: id, newStatus: .rejected)
//    }
//
//    func pendingLeave(id: String) {
//        updateLeaveStatus(id: id, newStatus: .pending)
//    }
//
//    func updateOvertimeStatus(id: String, newStatus: Status) {
//        isLoading = true
//        errorMessage = nil
//        
//        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
//            guard let self = self else { return }
//            self.isLoading = false
//            
//            if let index = self.overtimeList.firstIndex(where: { $0.overtimeID == id }) {
//                var updatedItem = self.overtimeList[index]
//                updatedItem.status = newStatus
//                self.overtimeList[index] = updatedItem
//                
//                // Update detail if it's the same item
//                if self.overtimeDetail?.overtimeID == id {
//                    self.overtimeDetail?.status = newStatus
//                }
//                
//                print("✅ Mock: Overtime \(id) status updated to \(newStatus.rawValue)")
//            } else {
//                self.errorMessage = "Overtime not found"
//                print("❌ Mock: Failed to update - Overtime \(id) not found")
//            }
//        }
//    }
//
//    func approveOvertime(id: String) {
//        updateOvertimeStatus(id: id, newStatus: .approved)
//    }
//
//    func rejectOvertime(id: String) {
//        updateOvertimeStatus(id: id, newStatus: .rejected)
//    }
//
//    func pendingOvertime(id: String) {
//        updateOvertimeStatus(id: id, newStatus: .pending)
//    }
//    
//    func refreshAllLists() {
//        // This method just triggers a UI refresh, doesn't reset data
//        objectWillChange.send()
//        print("📊 Mock: Current counts - Permissions: \(permissionList.count), Leaves: \(leaveList.count), Overtime: \(overtimeList.count)")
//    }
//}
