import SwiftUI
import Combine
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
                .environmentObject(updateProfileViewModel)
        }
        .sheet(isPresented: $choosingPhoto){
            VStack(alignment: .leading, spacing: 16){
                PrimaryButton(title: "Take photo", backgroundColor: Color.clear, textColor: Color.prime, shadow: 0, border: Color.secon){
                    showingCamera = true
                }
                .fullScreenCover(isPresented: $showingCamera, content: {
                    CameraView(image: $selectImage)
                        .environmentObject(updateProfileViewModel)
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


struct PreviewProfilePicture: View {
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme
    var imageURL: String = ""
    
    @State private var scale: CGFloat = 1.0
    @State private var lastScale: CGFloat = 1.0
    @State private var offset: CGSize = .zero
    @State private var lastOffset: CGSize = .zero
    
    private let minScale: CGFloat = 1.0
    private let maxScale: CGFloat = 4.0
    
    @EnvironmentObject  var updateProfileViewModel: UploadFileImageViewModel
    
    var body: some View {
        VStack{
            HStack{
                Button(action: {
                    withAnimation{
                        dismiss()
                    }
                }, label: {
                    Image(systemName: "xmark")
                        .foregroundStyle(colorScheme == .dark ? Color.white : Color.black)
                })
                .buttonStyle(CustomButtonStyle())
                .padding()
                Spacer()
            }
            .padding(.top)
            .opacity(scale > 1 ? 0 : 1)
            .animation(.easeInOut(duration: 0.2), value: scale)
            
            Spacer()

            
            HStack{
                KFImageView(
                    imageUrl: (updateProfileViewModel.urlImage != nil ? updateProfileViewModel.urlImage : imageURL) ?? "http://96.9.81.187:9091/api/v1/files/preview-file/670f6152-05ea-49bd-a4e8-af4282c22cd7.jpg",
                    cornerRadius: 0,
                    fillContainer: true
                )
                .scaleEffect(scale)
                .offset(offset)
                .gesture(
                    MagnificationGesture()
                        .onChanged { value in
                            let delta = value / lastScale
                            lastScale = value
                            scale = min(max(scale * delta, minScale), maxScale)
                        }
                        .onEnded { _ in
                            lastScale = 1.0
                            withAnimation(.spring(response: 0.3)) {
                                if scale < minScale {
                                    scale = minScale
                                    offset = .zero
                                    lastOffset = .zero
                                } else {
                                    validateOffset()
                                }
                            }
                        }
                )
                .simultaneousGesture(
                    DragGesture()
                        .onChanged { value in
                            guard scale > 1 else { return }
                            offset = CGSize(
                                width: lastOffset.width + value.translation.width,
                                height: lastOffset.height + value.translation.height
                            )
                        }
                        .onEnded { _ in
                            withAnimation(.spring(response: 0.3)) {
                                validateOffset()
                                lastOffset = offset
                            }
                        }
                )
                .onTapGesture(count: 2) {
                    withAnimation(.spring(response: 0.3)) {
                        if scale > 1 {
                            scale = 1
                            offset = .zero
                            lastOffset = .zero
                        } else {
                            scale = 2.5
                        }
                    }
                }
            }
            .frame(maxHeight: 300)
            
            Spacer()
        }
        .contentShape(Rectangle())
    }
    
    private func validateOffset() {
        let imageWidth: CGFloat = UIScreen.main.bounds.width
        let imageHeight: CGFloat = 300
        
        let maxOffsetX = (imageWidth * (scale - 1)) / 2
        let maxOffsetY = (imageHeight * (scale - 1)) / 2
        
        offset.width = min(max(offset.width, -maxOffsetX), maxOffsetX)
        offset.height = min(max(offset.height, -maxOffsetY), maxOffsetY)
        
        if scale <= 1 {
            offset = .zero
            lastOffset = .zero
        }
    }
}

struct CameraView: UIViewControllerRepresentable {
    @EnvironmentObject var updateProfileViewModel: UploadFileImageViewModel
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
