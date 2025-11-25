import Foundation
protocol ExportExcelProtocol {
    func exportExcel(month: Int) async throws -> (data: Data, filename: String)
}

extension UserService: ExportExcelProtocol {
    func exportExcel(month: Int) async throws -> (data: Data, filename: String) {
        let endpoint = APIEndpoints.exportExcel(month: month)
        return try await NetworkManager.shared.downloadFile(
            from: endpoint,
            requiresAuth: true
        )
    }
}

@MainActor
class ExportExcelViewModel: ObservableObject {
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var successMessage: String?
    @Published var fileURL: URL?
    @Published var showShareSheet: Bool = false
    
    func exportExcel(month: Int) async {
        isLoading = true
        errorMessage = nil
        successMessage = nil
        
        do {
            let (data, filename) = try await UserService.shared.exportExcel(month: month)
            
            // Save to temporary directory for sharing
            if let url = saveToTempDirectory(data: data, filename: filename) {
                fileURL = url
                showShareSheet = true
                successMessage = "File ready to share: \(filename)"
            }
            
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    private func saveToTempDirectory(data: Data, filename: String) -> URL? {
        let fileManager = FileManager.default
        guard let tempURL = fileManager.urls(for: .cachesDirectory, in: .userDomainMask).first else {
            return nil
        }
        
        let fileURL = tempURL.appendingPathComponent(filename)
        
        do {
            try data.write(to: fileURL)
            print("File saved to: \(fileURL.path)")
            return fileURL
        } catch {
            print("Error saving file: \(error)")
            errorMessage = "Failed to save file"
            return nil
        }
    }
    
    func clearMessages() {
        errorMessage = nil
        successMessage = nil
    }
}
