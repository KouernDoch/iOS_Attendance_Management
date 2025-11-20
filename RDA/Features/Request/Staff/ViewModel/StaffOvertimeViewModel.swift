import Foundation

@MainActor
class StaffOvertimeViewModel: ObservableObject {
    @Published var errorMessage: String?
    @Published var isLoading = false
    @Published var staffOvertime: StaffOvertimeResponse?
    @Published var listStaffOvertime: StaffOvertimePayload?
    
    // overtime staff detail response
    @Published var staffOvertimeDetailPayload: StaffOvertimeDetailPayload?
    
    // create overtime staff response
    @Published var createStaffOvertimePayload: CreateStaffOvertimePayload?
    @Published var isCreateSuccess: CreateStaffOvertimeResponse?
    
    // update overtime staff response
    @Published var updateStaffOvertimePayload: UpdateStaffOvertimePayload?
    @Published var isUpdateSuccess: UpdateStaffOvertimeResponse?
    
    // delete overtime staff response
    @Published var deleteStaffOvertimePayload: DeleteStaffOvertimeResponse?
    // reload task
    private var loadTask: Task<Void, Never>?
    
    func getStaffOvertime() async {
        loadTask?.cancel()
        
        loadTask = Task{
            isLoading = true
            defer { isLoading = false }
            
            do {
                let response = try await StaffOvertimeService.shared.getStaffOvertime()
                
                guard !Task.isCancelled else { return }
                
                self.staffOvertime = response
                if response.status == "OK" {
                    self.listStaffOvertime = response.payload
                }else{
                    self.errorMessage = response.message
                }
            } catch {
                guard !Task.isCancelled else { return }
                self.errorMessage = error.localizedDescription
            }
        }
        await loadTask?.value
    }
    
    func getStaffOvertimeById(staffId: String) async {
        isLoading = true
        defer {isLoading = false}
        
        do{
            let response = try await StaffOvertimeService.shared.getStaffOvertimeById(staffId: staffId)
            if response.status == "OK"{
                self.staffOvertimeDetailPayload = response.payload
            }else{
                self.errorMessage = response.message
            }
        }catch{
            self.errorMessage = error.localizedDescription
        }
    }
    
    func createStaffOvertime(requestBody: CreateStaffOvertimeRequest) async {
        isLoading = true
        defer {isLoading = false}
        
        self.isCreateSuccess = nil
        
        do{
            let response = try await StaffOvertimeService.shared.createStaffOvertime(requestBody: requestBody)
            self.isCreateSuccess = response
            if response.status == "CREATED"{
                print("Create overtime successfully")
                self.createStaffOvertimePayload = response.payload
                NativeAlertManager.shared.showSuccessMessage(title: "created overtime successfully",message: "Your overtime request has been created.")
                await getStaffOvertime()
            }else{
                self.errorMessage = response.message
            }
        }catch{
            print("NETWORK ERROR:", error.localizedDescription)
            self.errorMessage = error.localizedDescription
            NativeAlertManager.shared.showError(title: "warning create overtime", message: error.localizedDescription)
        }
    }
    
    func updateStaffOvertime(requestBody: UpdateStaffOvertimeRequest, staffId: String) async {
        isLoading = true
        defer {isLoading = false}
        
        self.isUpdateSuccess = nil
        
        do{
            let response = try await StaffOvertimeService.shared.updateStaffOvertime(requestBody: requestBody, staffId: staffId)
            self.isUpdateSuccess = response
            if response.status == "OK"{
                print("Update overtime successfully")
                self.updateStaffOvertimePayload = response.payload
                NativeAlertManager.shared.showSuccessMessage(title: "update overtime successfully",message: "Your overtime request has been updated.")
                await getStaffOvertime()
            }else{
                self.errorMessage = response.message
            }
        }catch{
            print("NETWORK ERROR:", error.localizedDescription)
            self.errorMessage = error.localizedDescription
            NativeAlertManager.shared.showError(title: "warning update overtime", message: error.localizedDescription)
        }
    }
    
    func deleteStaffOvertimeById(staffId: String) async {
        isLoading = true
        defer {isLoading = false}
        
        do{
            let response = try await StaffOvertimeService.shared.deleteStaffOvertimeById(staffId: staffId)
            if response.status == "OK"{
                print("Delete overtime successfully")
                self.deleteStaffOvertimePayload = response
                await getStaffOvertime()
            }else{
                self.errorMessage = response.message
            }
        }catch{
            print("NETWORK ERROR:", error.localizedDescription)
            self.errorMessage = error.localizedDescription
        }
    }
}
