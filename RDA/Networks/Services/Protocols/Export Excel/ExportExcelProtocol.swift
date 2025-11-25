import Foundation
protocol ExportExcelProtocol {
    func exportExcel(
        month: Int,
        role: String,
        classId: String?,
        status: String?
    ) async throws -> (data: Data, filename: String)
}

extension UserService: ExportExcelProtocol {
    func exportExcel(
        month: Int,
        role: String,
        classId: String? = nil,
        status: String? = nil
    ) async throws -> (data: Data, filename: String) {
        let endpoint = APIEndpoints.exportExcel(
            month: month,
            role: role,
            classId: classId,
            status: status
        )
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
    
    // Add classes list
    @Published var classes: [ClassModel] = []
    @Published var isLoadingClasses: Bool = false
    
    func fetchClasses() async {
        isLoadingClasses = true
        
        do {
            let response = try await DashboardAdminService.shared.getAllClass()
            
            if response.status == "OK" {
                classes = response.payload.map { ClassModel(from: $0) }
            }
        } catch {
            errorMessage = "Failed to load classes: \(error.localizedDescription)"
        }
        
        isLoadingClasses = false
    }
    
    func exportExcel(
        month: Int,
        role: String,
        classId: String?,
        status: String?
    ) async {
        isLoading = true
        errorMessage = nil
        successMessage = nil
        
        do {
            let (data, filename) = try await UserService.shared.exportExcel(
                month: month,
                role: role,
                classId: classId,
                status: status
            )
            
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
//struct ClassModel: Identifiable, Hashable {
//    let id: String
//    let name: String
//    
//    static let allClasses = [
//        ClassModel(id: "1dde10e7-bd65-4f43-891c-25319e086abc", name: "PVH"),
//        ClassModel(id: "2dde10e7-bd65-4f43-891c-25319e086abc", name: "BTB"),
//        ClassModel(id: "3dde10e7-bd65-4f43-891c-25319e086abc", name: "SR"),
//        ClassModel(id: "4dde10e7-bd65-4f43-891c-25319e086abc", name: "KPS"),
//        ClassModel(id: "5dde10e7-bd65-4f43-891c-25319e086abc", name: "PP")
//    ]
//}

struct ClassModel: Identifiable, Hashable {
    let id: String
    let name: String
    
    // Initialize from API response
    init(id: String, name: String) {
        self.id = id
        self.name = name
    }
    
    // Initialize from GetAllClassModelPayload
    init(from payload: GetAllClassModelPayload) {
        self.id = payload.classID
        self.name = payload.className
    }
}
