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
    
    // update overtime staff response
    @Published var updateStaffOvertimePayload: UpdateStaffOvertimePayload?
    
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
        do{
            let response = try await StaffOvertimeService.shared.createStaffOvertime(requestBody: requestBody)
            if response.status == "CREATED"{
                print("Create overtime successfully")
                self.createStaffOvertimePayload = response.payload
                await getStaffOvertime()
            }else{
                self.errorMessage = response.message
            }
        }catch{
            print("NETWORK ERROR:", error.localizedDescription)
            self.errorMessage = error.localizedDescription
        }
    }
    
    func updateStaffOvertime(requestBody: UpdateStaffOvertimeRequest, staffId: String) async {
        isLoading = true
        defer {isLoading = false}
        
        do{
            let response = try await StaffOvertimeService.shared.updateStaffOvertime(requestBody: requestBody, staffId: staffId)
            if response.status == "OK"{
                print("Update overtime successfully")
                self.updateStaffOvertimePayload = response.payload
                await getStaffOvertime()
            }else{
                self.errorMessage = response.message
            }
        }catch{
            print("NETWORK ERROR:", error.localizedDescription)
            self.errorMessage = error.localizedDescription
        }
    }
    
    func deleteStaffOvertimeById(staffId: String) async {
        loadTask?.cancel()
        
        loadTask = Task{
            
        }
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

    func loadAdminProfilesssssss() async {
        loadTask?.cancel()
        
        loadTask = Task {
            isLoading = true
            errorMessage = nil
            
            do {
                let response = try await UserService.shared.loadAdminProfile()
                
                guard !Task.isCancelled else { return }
                
                if response.status == "OK" {
//                    user = response.payload
                } else {
                    errorMessage = "Failed to load profile"
                }
            } catch {
                guard !Task.isCancelled else { return }
                errorMessage = error.localizedDescription
            }
            
            isLoading = false
        }
        
        await loadTask?.value
    }
    
}
