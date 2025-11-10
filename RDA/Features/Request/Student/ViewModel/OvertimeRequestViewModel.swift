import Foundation

@MainActor
class OvertimeRequestViewModel: ObservableObject{
    @Published var errorMessage: String?
    @Published var isLoading: Bool = false
    @Published var overtime: OvertimeResponse?
    @Published var overtimeResponsePayload: OvertimeResponsePayload?
    @Published var overtimeResponseList: [OvertimeResponseItem] = []
    
    func getMyOvertime() async {
        isLoading = true
        defer { isLoading = false }  // ensures it resets at the end

        do {
            let response = try await OvertimeService.shared.getMyOvertime()
            self.overtime = response
            if response.status == "OK" {
                self.overtimeResponsePayload = response.payload
                self.overtimeResponseList = response.payload.items
            } else {
                self.errorMessage = response.message
            }
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }

}
