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
    
    private var loadTask: Task<Void, Never>?
    
    func fetchTodayRequestPermission(page: Int, size: Int) async{
        
        loadTask?.cancel()

        loadTask = Task {
            isLoading = true
            errorMessage = nil
            todayRequestPerModelResponse = nil
            
            do{
                isLoading = true
                let response = try await DashboardAdminService.shared.getTotayRequestPermission(page: page, size: size)
                todayRequestPerModelResponse = response
                
                guard !Task.isCancelled else {
                    isLoading = false
                    return
                }

                if response.status == "OK" {
//                todayRequestPerModelPayload = response.payload
                    todayRequestPerModelItem = response.payload.items
                    pagination = response.payload.pagination
                }
                isLoading = false
            }catch{
                
                guard !Task.isCancelled else {
                    isLoading = false
                    return
                }

                errorMessage = error.localizedDescription
                isLoading = false
            }
            isLoading = false
        }
        await loadTask?.value
    }
}
