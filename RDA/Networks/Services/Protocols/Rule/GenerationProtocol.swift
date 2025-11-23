import Foundation

protocol GenerationProtocol{
    func getAllGeneration() async throws -> GenerationModel
}
