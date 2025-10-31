import Foundation

class MockDataViewModel: ObservableObject {
    
    @Published var permissionList: [Item] = []
    @Published var leaveList: [Item] = []
    @Published var permissionDetail: PermissionDetail?
    @Published var leaveDetail: PermissionDetail?
    @Published var overtimeList: [PayloadItem] = []
    @Published var overtimeDetail: PayloadItem? = nil
    @Published var errorMessage: String?
    @Published var isLoading: Bool = false
    
    
    private var mockPermissions: [Item] = []
    private var mockLeaves: [Item] = []
    private var mockOvertimeList: [PayloadItem] = []
    
    init() {
        generateMockPermissionData()
        generateMockLeaveData()
        generateMockOvertimeData()
    }
    
    
    private func generateMockPermissionData() {
        mockPermissions = (1...10).map { i in
            let user = AppUser(
                userID: UUID().uuidString,
                fullName: "User \(i)",
                email: "user\(i)@example.com",
                userInfo: UserInfor(role: "Student", imageURL: "", university: "RUPP"),
                createdAt: "2025-10-01T09:00:00Z",
                updatedAt: "2025-10-30T09:00:00Z"
            )
            
            let adminResponse = i % 2 == 0 ? AdminResponseDTO(responseDialog: "Approved by Admin \(i)") : nil
            
            return Item(
                permissionID: UUID().uuidString,
                appUser: user,
                categoryType: ["Leave Early", "LATE", "Go Outside"].randomElement()!,
                requestDate: "2025-10-\(String(format: "%02d", i))",
                leaveTime: i % 2 == 0 ? "14:00" : nil,
                shift: ["MORNING", "AFTERNOON", "NIGHT"].randomElement()!,
                reason: "Reason \(i) — Personal or urgent matter.",
                status: [Status.pending, .approved, .rejected].randomElement()!,
                createdAt: "2025-10-01T09:00:00Z",
                updatedAt: "2025-10-30T09:00:00Z",
                adminResponseDTO: adminResponse
            )
        }
    }
    
   
    private func generateMockLeaveData() {
        mockLeaves = (1...10).map { i in
            let user = AppUser(
                userID: UUID().uuidString,
                fullName: "User \(i)",
                email: "user\(i)@example.com",
                userInfo: UserInfor(role: "Student", imageURL: "", university: "RUPP"),
                createdAt: "2025-10-01T09:00:00Z",
                updatedAt: "2025-10-30T09:00:00Z"
            )
            
            let adminResponse = i % 2 == 0 ? AdminResponseDTO(responseDialog: "Approved by Admin \(i)") : nil
            
            return Item(
                permissionID: UUID().uuidString,
                appUser: user,
                categoryType: ["Special Leave", "Annual Leave", "Sick Leave"].randomElement()!,
                requestDate: "2025-10-\(String(format: "%02d", i))",
                leaveTime: i % 2 == 0 ? "14:00" : nil,
                shift: ["MORNING", "AFTERNOON", "NIGHT"].randomElement()!,
                reason: "Reason \(i) — Health or family matters.",
                status: [Status.pending, .approved, .rejected].randomElement()!,
                createdAt: "2025-10-01T09:00:00Z",
                updatedAt: "2025-10-30T09:00:00Z",
                adminResponseDTO: adminResponse
            )
        }
    }
    
    private func generateMockOvertimeData() {
        mockOvertimeList = (1...10).map { i in
            let startHour = Int.random(in: 17...19)
            let endHour = startHour + Int.random(in: 1...3)
            
            let startedTime = EdTime(hour: startHour, minute: 0, second: 0, nano: 0)
            let endedTime = EdTime(hour: endHour, minute: 0, second: 0, nano: 0)
            
            let user = CurrentUserInfo(
                userID: UUID().uuidString,
                fullName: "Employee \(i)",
                email: "employee\(i)@company.com",
                userInfo: UserInfoOvertime(
                    additionalProp1: AdditionalProp(),
                    additionalProp2: AdditionalProp(),
                    additionalProp3: AdditionalProp()
                ),
                createdAt: "2025-10-01T09:00:00Z",
                updatedAt: "2025-10-30T09:00:00Z"
            )
            
            return PayloadItem(
                overtimeID: UUID().uuidString,
                requestTime: "2025-10-\(String(format: "%02d", i))",
                startedTime: startedTime,
                endedTime: endedTime,
                objective: "Finish project module \(i)",
                duration: "\(endHour - startHour) hours",
                status: [Status.pending, .approved, .rejected].randomElement()!,
                isWeekDay: Bool.random(),
                rejectionReason: i % 3 == 0 ? "Overtime not required on this day" : "",
                currentUser: user,
                createdAt: "2025-10-01T09:00:00Z",
                updatedAt: "2025-10-30T09:00:00Z"
            )
        }
    }
    
   
    
    func getPermissionData() {
        isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.isLoading = false
            self.permissionList = self.mockPermissions
            print("✅ Mock: Loaded \(self.permissionList.count) permission items")
        }
    }
    
    func getPermissionById(_ id: String) {
        isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.isLoading = false
            if let found = self.mockPermissions.first(where: { $0.permissionID == id }) {
                self.permissionDetail = PermissionDetail(
                    permissionID: found.permissionID,
                    appUser: found.appUser,
                    categoryType: found.categoryType,
                    requestDate: found.requestDate,
                    requestTime: found.leaveTime ?? "N/A",
                    shift: found.shift,
                    reason: found.reason,
                    status: found.status,
                    createdAt: found.createdAt,
                    updatedAt: found.updatedAt
                )
                print("✅ Mock: Found permission \(id)")
            } else {
                self.errorMessage = "Permission not found"
                print("❌ Mock: Permission not found for \(id)")
            }
        }
    }
    
    
    func postPermissionData(_ request: PermissionRequest) {
        let newItem = Item(
            permissionID: UUID().uuidString,
            appUser: AppUser(
                userID: UUID().uuidString,
                fullName: "Mock User",
                email: "mock@example.com",
                userInfo: UserInfor(role: "Student", imageURL: "", university: "RUPP"),
                createdAt: "2025-10-31T09:00:00Z",
                updatedAt: "2025-10-31T09:00:00Z"
            ),
            categoryType: "LATE",
            requestDate: request.requestDate ?? "",
            leaveTime: request.leaveTime,
            shift: "MORNING",
            reason: request.reason ?? "",
            status: .pending,
            createdAt: "2025-10-31T09:00:00Z",
            updatedAt: "2025-10-31T09:00:00Z",
            adminResponseDTO: nil
        )
        
        mockPermissions.append(newItem)
        permissionList.append(newItem)
        print("✅ Mock: Added new permission \(newItem.permissionID)")
    }
    
    
    
    func getLeaveData() {
        isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.isLoading = false
            self.leaveList = self.mockLeaves
            print("✅ Mock: Loaded \(self.leaveList.count) leave items")
        }
    }
    
    func getLeaveById(_ id: String) {
        isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.isLoading = false
            if let found = self.mockLeaves.first(where: { $0.permissionID == id }) {
                self.leaveDetail = PermissionDetail(
                    permissionID: found.permissionID,
                    appUser: found.appUser,
                    categoryType: found.categoryType,
                    requestDate: found.requestDate,
                    requestTime: found.leaveTime ?? "N/A",
                    shift: found.shift,
                    reason: found.reason,
                    status: found.status,
                    createdAt: found.createdAt,
                    updatedAt: found.updatedAt
                )
                print("✅ Mock: Found leave \(id)")
            } else {
                self.errorMessage = "Leave not found"
                print("❌ Mock: Leave not found for \(id)")
            }
        }
    }
    
    func postLeaveData(_ request: PermissionRequest) {
        let newLeave = Item(
            permissionID: UUID().uuidString,
            appUser: AppUser(
                userID: UUID().uuidString,
                fullName: "Mock User",
                email: "mock@example.com",
                userInfo: UserInfor(role: "Student", imageURL: "", university: "RUPP"),
                createdAt: "2025-10-31T09:00:00Z",
                updatedAt: "2025-10-31T09:00:00Z"
            ),
            categoryType: "Annual Leave",
            requestDate: request.requestDate ?? "",
            leaveTime: request.leaveTime,
            shift: "AFTERNOON",
            reason: request.reason ?? "",
            status: .pending,
            createdAt: "2025-10-31T09:00:00Z",
            updatedAt: "2025-10-31T09:00:00Z",
            adminResponseDTO: nil
        )
        
        mockLeaves.append(newLeave)
        leaveList.append(newLeave)
        print("✅ Mock: Added new leave \(newLeave.permissionID)")
    }
    
    func getAllOvertime() {
        isLoading = true
        errorMessage = ""
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.isLoading = false
            self.overtimeList = self.mockOvertimeList
            print("✅ Loaded mock overtime list (\(self.overtimeList.count) items)")
        }
    }
        
    func getOvertimeById(id: String) {
        isLoading = true
        errorMessage = ""
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.isLoading = false
            if let found = self.mockOvertimeList.first(where: { $0.overtimeID == id }) {
                self.overtimeDetail = found
                print("✅ Found overtime with ID \(id)")
            } else {
                self.errorMessage = "Overtime not found"
                print("❌ Overtime not found for ID \(id)")
            }
        }
    }
    
    func postOvertimeRequest(objective: String, startedHour: Int, endedHour: Int) {
        isLoading = true
        errorMessage = ""
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [self] in
            
            guard endedHour > startedHour else {
                self.isLoading = false
                self.errorMessage = "Invalid time range: End hour must be greater than start hour"
                print("❌ Invalid overtime request")
                return
            }
            
            let user = CurrentUserInfo(
                userID: UUID().uuidString,
                fullName: "Mock User",
                email: "mock@company.com",
                userInfo: UserInfoOvertime(
                    additionalProp1: AdditionalProp(),
                    additionalProp2: AdditionalProp(),
                    additionalProp3: AdditionalProp()
                ),
                createdAt: "2025-10-01T09:00:00Z",
                updatedAt: "2025-10-31T09:00:00Z"
            )
            
            let startedTime = EdTime(hour: startedHour, minute: 0, second: 0, nano: 0)
            let endedTime = EdTime(hour: endedHour, minute: 0, second: 0, nano: 0)
            let newOvertime = PayloadItem(
                overtimeID: UUID().uuidString,
                requestTime: ISO8601DateFormatter().string(from: Date()),
                startedTime: startedTime,
                endedTime: endedTime,
                objective: objective,
                duration: "\(endedHour - startedHour) hours",
                status: .pending,
                isWeekDay: true,
                rejectionReason: "",
                currentUser: user,
                createdAt: ISO8601DateFormatter().string(from: Date()),
                updatedAt: ISO8601DateFormatter().string(from: Date())
            )
            
            // 4. Append to mock list
            self.overtimeList.append(newOvertime)
            self.isLoading = false
            
            print("✅ Mock overtime posted successfully: \(newOvertime.objective)")
        }
    }
    
}
