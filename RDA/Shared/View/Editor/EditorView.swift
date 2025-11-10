import SwiftUI
import PhotosUI
import UIKit

struct EditorView: View {
    @State var selectedItem: PhotosPickerItem?
    @State var selectImage: UIImage?
    var imageUrl: String
    @State var choosingPhoto: Bool = false
    @StateObject var updateProfileViewModel: UploadFileImageViewModel = UploadFileImageViewModel()
    @StateObject var profileViewModel = ProfileAdminViewModel()
    
    @State private var showingCamera: Bool = false
    @State private var isSeePicture: Bool = false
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
                                    .stroke(Color.white, lineWidth: 2)
                            }
                            .clipShape(RoundedRectangle(cornerRadius: 100))
                        VStack{
                            Image(systemName: "camera")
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
        .onTapGesture {
            isSeePicture.toggle()
        }
        .shadow(radius: 2)
        .fullScreenCover(isPresented: $isSeePicture){
            PreviewProfilePicture(imageURL: imageUrl)
        }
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
                    await updateProfileViewModel.uploadProfileImage(image)
                    if let errorMessage = updateProfileViewModel.errorMessage{
                        print("erorr: \(errorMessage)")
                    }
                }
            }
            
        }
    }
}
#Preview{
    PreviewProfilePicture()
        .environmentObject(LanguageManager.shared)
}

struct PreviewProfilePicture: View {
    @Environment(\.dismiss) var dismiss
    var imageURL: String = ""
    var body: some View {
        VStack{
            HStack{
                Button(action: {
                    withAnimation{
                        dismiss()
                    }
                }, label: {
                    Image(systemName: "xmark")
                })
                .buttonStyle(CustomButtonStyle())
                .padding()
                Spacer()
            }
            .padding(.top)
            KFImageView(imageUrl: imageURL, size: .infinity, cornerRadius: 0)
        }
        .padding()
        .onTapGesture {
            withAnimation(.snappy){
                dismiss()
            }
        }
    }
}

struct CameraView: UIViewControllerRepresentable {
    @StateObject var updateProfileViewModel: UploadFileImageViewModel = UploadFileImageViewModel()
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
                Task {
                    await parent.updateProfileViewModel.uploadProfileImage(image)
                }
            }
            parent.presentationMode.wrappedValue.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.presentationMode.wrappedValue.dismiss()
        }
    }
}
