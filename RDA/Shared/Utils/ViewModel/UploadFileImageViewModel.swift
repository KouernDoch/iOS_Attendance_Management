import Foundation
import UIKit
@MainActor
final class UploadFileImageViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var successMessage: String?
    @Published var user: AdminProfileModel?
    @Published var urlImage: String?

    func uploadProfileImage(_ image: UIImage) async {
        isLoading = true
        errorMessage = nil
        successMessage = nil
        do {
            isLoading = true
            let uploadResponse = try await NetworkManager.shared.uploadFile(
                to: "\(APIEndpoints.baseURL)/files/upload-file",
                image: image,
                type: UploadFileImageModel.self,
                requiresAuth: true
            )
            
            guard let imageUrl = uploadResponse.payload.fileURL else {
                throw NetworkError.custom("Upload succeeded but missing file URL.")
            }
            
            print("Image uploaded successfully: \(imageUrl)")
            
            let updateURL = "\(APIEndpoints.baseURL)/auths/change-profile?imageUrl=\(imageUrl)"
            
            let response = try await NetworkManager.shared.patchData(
                to: updateURL,
                requiresAuth: true, type: AdminProfileModel.self
            )
            
            self.user = response
            self.urlImage = response.payload?.userInfo?.imageURL
            self.successMessage = "Profile updated successfully!"
            print("Profile updated with image URL: \(imageUrl)")
            isLoading = false
        } catch {
            if let netError = error as? NetworkError {
                self.errorMessage = netError.localizedDescription
            } else {
                self.errorMessage = error.localizedDescription
            }
            isLoading = false
        }
        isLoading = false
    }
}
struct UploadFileImageModel: Codable {
    let message, status, requestedTime: String
    let payload: UploadFileImagePayload
}

struct UploadFileImagePayload: Codable {
    let fileName, fileType: String
    let fileURL: String?
    let fileSize: Int

    enum CodingKeys: String, CodingKey {
        case fileName, fileType
        case fileURL = "fileUrl"
        case fileSize
    }
}
