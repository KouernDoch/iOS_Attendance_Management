import Foundation
class GenerationService: GenerationProtocol{
    static let shared = GenerationService()
    private init(){}

    func getAllGeneration() async throws -> GenerationModel {
        let response = try await NetworkManager.shared.fetchData(from: "\(APIEndpoints.baseURL)/generation", method: .GET, type: GenerationModel.self, requiresAuth: true)
        return response
    }
}
