import Foundation
protocol CenterProtocol{
    func createCenter(request: CenterRequest) async throws -> CenterResponse
}
