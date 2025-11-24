import Foundation
class CenterService: CenterProtocol{
    static let shared = CenterService()
    private init(){}
    
    func createCenter(request: CenterRequest) async throws -> CenterResponse{
        let res = try await NetworkManager.shared.postData(to: APIEndpoints.createCenter(), body: request, requiresAuth: true, type: CenterResponse.self)
        return res
    }
    func getCurrentCenter() async throws -> CenterResponse{
        let res = try await NetworkManager.shared.fetchData(from: APIEndpoints.createCenter(), method: .GET, type: CenterResponse.self, requiresAuth: true)
        return res
    }
}
