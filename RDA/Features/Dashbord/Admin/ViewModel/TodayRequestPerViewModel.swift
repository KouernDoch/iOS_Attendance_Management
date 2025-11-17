import Foundation

@MainActor
class TodayRequestPerViewModel: ObservableObject{
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
    @Published var todayRequestPerModelResponse: TodayRequestPerModelResponse?
//    @Published var todayRequestPerModelPayload: TodayRequestPerModelPayload?
//    @Published var todayRequestPerModelItem: [TodayRequestPerModelItem] = []
    @Published var todayRequestPerModelItem: [TodayRequestPerModelItem] = []
//    @Published var todayRequestPerModelAppUser: TodayRequestPerModelAppUser?
    @Published var pagination: TodayRequestPerModelPagination?
    
    func fetchTodayRequestPermission(page: Int, size: Int) async{
        isLoading = true
        do{
            isLoading = true
            let response = try await DashboardAdminService.shared.getTotayRequestPermission(page: page, size: size)
            todayRequestPerModelResponse = response
            if response.status == "OK" {
//                todayRequestPerModelPayload = response.payload
                todayRequestPerModelItem = response.payload.items
                pagination = response.payload.pagination
            }
            isLoading = false
        }catch{
            errorMessage = error.localizedDescription
            isLoading = false
        }
        isLoading = false
    }
}
