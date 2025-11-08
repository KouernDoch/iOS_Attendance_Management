import SwiftUI
import PhotosUI

struct EditorView: View {
    @State var selectedItem: PhotosPickerItem?
    @State var selectImage: UIImage?
    var imageUrl: String
    @State var choosingPhoto: Bool = false
    
    @State private var showingCamera: Bool = false
    var body: some View {
        VStack{
                if let selectImage = selectImage{
                    ZStack{
                        Image(uiImage: selectImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 65, height: 65)
                            .overlay{
                                RoundedRectangle(cornerRadius: 100)
                                    .stroke(Color.whi, lineWidth: 2)
                            }
                            .clipShape(RoundedRectangle(cornerRadius: 100))
                        VStack{                         Image(systemName: "camera")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 12, height: 12)
                                .foregroundStyle(Color.black)
                                .onTapGesture {
                                    choosingPhoto = true
                                }
                            
                        }
                        .padding(5)
                        .background(Color.white)
                        .cornerRadius(100)
                        .offset(x: 22, y: 22)
                        
                    }
                }else{
                    UserProfile(imageUrl: imageUrl, choosingPhoto: $choosingPhoto)
                }
        }
        .shadow(radius: 2)
        .sheet(isPresented: $choosingPhoto){
            VStack(alignment: .leading, spacing: 16){
                PrimaryButton(title: "Take photo", backgroundColor: Color.clear, textColor: Color.prime, shadow: 0, border: Color.secon){
                    showingCamera = true
                }
                .fullScreenCover(isPresented: $showingCamera, content: {
                    CameraView(image: $selectImage)
                        .onDisappear {
                            choosingPhoto = false
                        }
                        .ignoresSafeArea(.all)
                })
                PhotosPicker(selection: $selectedItem, matching: .images, photoLibrary: .shared()){
                    Text(LanguageManager.shared.localizedString(forKey: "Select photo"))
                        .font(.custom(LanguageManager.shared.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                        .padding(.vertical, 12)
                        .frame(maxWidth: .infinity)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
            }
            .padding()
            .padding(.top, 8)
//            .presentationDetents([.medium]
            .presentationCornerRadius(24)
            .presentationDetents([.fraction(0.3), .medium])
            .presentationDragIndicator(.visible)
            Spacer()
        }
        .onChange(of: selectedItem) { previous, current in
            guard let newItem = current else { return }
            Task {
                if let data = try? await newItem.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    await MainActor.run {
                        selectImage = image
                        selectedItem = nil
                        choosingPhoto = false
                    }
                    let result = try await NetworkManager.shared.uploadFile(to: "\(APIEndpoints.baseURL)/files/upload-file", image: image, type: UploadFileImageModel.self, requiresAuth: true)
//                    print("Upload Image success!\(result.payload.fileURL)")
                    if !result.payload.fileURL.isEmpty{
                        print("Upload Image success!\(result.payload.fileURL)")
                        let response = try await NetworkManager.shared.patchData(
                            to: "\(APIEndpoints.baseURL)/auths/change-profile?imageUrl=\(result.payload.fileURL)",
                            type: AdminProfileModel.self,
                        )
                        print("Update profile success: \(response.payload.userInfo.imageURL)")
                    }
                }
            }
            
        }
    }
}
#Preview{
     ProfileStaffView()
        .environmentObject(LanguageManager.shared)
}
@MainActor
func upldoadImage(image: UIImage) async{
    do{
        let result = try await NetworkManager.shared.uploadFile(to: "\(APIEndpoints.baseURL)/files/upload-file", image: image, type: UploadFileImageModel.self, requiresAuth: true)
        print("Upload Image success!\(result.payload.fileURL)")
    }catch{
        print("Error Image\(error.localizedDescription)")
    }
}


// MARK: - Welcome
struct UploadFileImageModel: Codable {
    let message, status, requestedTime: String
    let payload: UploadFileImagePayload
}

// MARK: - Payload
struct UploadFileImagePayload: Codable {
    let fileName, fileType: String
    let fileURL: String
    let fileSize: Int

    enum CodingKeys: String, CodingKey {
        case fileName, fileType
        case fileURL = "fileUrl"
        case fileSize
    }
}

import SwiftUI
import UIKit

struct CameraView: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.presentationMode) var presentationMode

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .camera
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {
        // Nothing to update here
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraView

        init(_ parent: CameraView) {
            self.parent = parent
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.image = image
            }
            parent.presentationMode.wrappedValue.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.presentationMode.wrappedValue.dismiss()
        }
    }
}

