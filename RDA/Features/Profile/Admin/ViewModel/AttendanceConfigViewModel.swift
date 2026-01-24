import Foundation

@MainActor
class AttendanceConfigViewModel: ObservableObject {

    @Published var errorMessage: String?
    @Published var isLoading = false
    @Published var attendanceConfigPayload: AttendanceConfigPayload?
    
    @Published var isCreateSuccess: AttendanceConfigResponse?
    
    func getAttendanceConfig() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            let response = try await AttendanceConfigService.shared.getAttendanceConfig()
            
            if response.status == "OK" {
                print("Get all attendance config successfully")
                self.attendanceConfigPayload = response.payload
            } else {
                self.errorMessage = response.message
            }
            
        } catch {
            print("Fail to fetch attendance config")
            self.errorMessage = error.localizedDescription
        }
    }
    
    func createAttendanceConfig(requestBody: AttendanceConfigRequest,isStaff: String = "false") async {
        isLoading = true
        defer {isLoading = false}
        
        self.isCreateSuccess = nil
        do {
            let response = try await AttendanceConfigService.shared.createAttendanceConfig(requestBody: requestBody,isStaff: isStaff)
            self.isCreateSuccess = response
            if response.status == "OK"{
                print("create attendance config successfully")
                self.attendanceConfigPayload = response.payload
                await getAttendanceConfig()
            }else{
                self.errorMessage = response.message
            }
        }catch{
            print("can not create attendance config")
            self.errorMessage = error.localizedDescription
        }
    }
}
