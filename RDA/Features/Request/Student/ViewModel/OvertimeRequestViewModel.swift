import Foundation

@MainActor
class OvertimeRequestViewModel: ObservableObject{
    
    static let shared = OvertimeRequestViewModel()
    @Published var errorMessage: String?
    @Published var isLoading: Bool = false
    @Published var overtime: OvertimeResponse?
    @Published var overtimeResponsePayload: OvertimeResponsePayload?
    @Published var overtimeResponseList: [OvertimeResponseItem] = []
    
    
    // overtime detail response
    @Published var overtimeDetailPayload: OvertimeDetailPayload?
    
    // create overtime response
    @Published var createOvertimePayload: CreateOvertimePayload?
    @Published var isCreateSuccess: CreateOvertimeResponse?
    
    // update overtime response
    @Published var updateOvertimePayload: UpdateOvertimePayload?
    @Published var isUpdateSuccess: UpdateOvertimeResponse?
    
    // delete overtime response
    @Published var deleteOvertimePayload: DeleteOvertimeResponse?
    
    // reload task
    private var loadTask: Task<Void, Never>?
    
    func getMyOvertime() async {
        loadTask?.cancel()
        
        loadTask = Task{
            isLoading = true
            defer { isLoading = false }  // ensures it resets at the end

            do {
                let response = try await OvertimeService.shared.getMyOvertime()
                
                guard !Task.isCancelled else { return }
                
                self.overtime = response
                if response.status == "OK" {
                    self.overtimeResponsePayload = response.payload
                    self.overtimeResponseList = response.payload.items
                } else {
                    self.errorMessage = response.message
                }
            } catch {
                guard !Task.isCancelled else { return }
                self.errorMessage = error.localizedDescription
            }
        }
        await loadTask?.value
    }
    
    func getOvertimeById(overtimeId: String) async {
        isLoading = true
        defer {isLoading = false}
        
        do {
            let response = try await OvertimeService.shared.getOvertimeById(overtimeId: overtimeId)
            if response.status == "OK" {
                self.overtimeDetailPayload = response.payload
            }else {
                self.errorMessage = response.message
            }
        }catch{
            self.errorMessage = error.localizedDescription
        }
    }
    
    func createOvertime(requestBody: CreateOvertimeRequestResponse) async {
        isLoading = true
        defer { isLoading = false }
        
        self.isCreateSuccess = nil
        
        do {
            let response = try await OvertimeService.shared.createOvertime(requestBody: requestBody)
            self.isCreateSuccess = response
            if response.status == "CREATED" {
                print("Create overtime success")
                self.createOvertimePayload = response.payload
                NativeAlertManager.shared.showSuccessMessage(title: "created overtime successfully",message: "Your overtime request has been created.")
                await getMyOvertime()
            } else {
                print("Backend returned error:", response.message)
                self.errorMessage = response.message
            }
        } catch {
            print("NETWORK ERROR:", error.localizedDescription)
            self.errorMessage = error.localizedDescription
            NativeAlertManager.shared.showError(title: "warning create overtime", message: error.localizedDescription)
        }
    }
    
    func updateOvertime(requestBody: UpdateOvertimeRequest, overtimeId: String) async {
        isLoading = true
        defer { isLoading = false }
        
        self.isUpdateSuccess = nil
        
        do {
            let response = try await OvertimeService.shared.updateOvertime(requestBody: requestBody, overtimeId: overtimeId)
            self.isUpdateSuccess = response
            if response.status == "OK" {
                print("Update overtime success")
                self.updateOvertimePayload = response.payload
                NativeAlertManager.shared.showSuccessMessage(title: "updated overtime successfully",message: "Your overtime request has been updated.")
                await getMyOvertime()
            }else {
                print("Backend returned error:", response.message)
                self.errorMessage = response.message
            }
        }catch{
            print("NETWORK ERROR:", error.localizedDescription)
            self.errorMessage = error.localizedDescription
            NativeAlertManager.shared.showError(title: "warning update overtime", message: error.localizedDescription)
        }
    }
    
    func deleteOvertime(overtimeId: String) async {
        isLoading = true
        defer { isLoading = false }
        
        do{
            let response = try await OvertimeService.shared.deleteOvertime(overtimeId: overtimeId)
            if response.status == "OK" {
                print("Delete overtime success")
                self.deleteOvertimePayload = response
                await getMyOvertime()
            }else{
                self.errorMessage = response.message
            }
        }catch{
            print("NETWORK ERROR:", error.localizedDescription)
            self.errorMessage = error.localizedDescription
        }
    }
}
