import SwiftUI
import PhotosUI

struct EditorView: View {
    @State var selectedItem: PhotosPickerItem?
    @State var selectImage: UIImage?
    @Binding var imageUrl: String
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
                    UserProfile(imageUrl: $imageUrl, choosingPhoto: $choosingPhoto)
                }
        }
        .shadow(radius: 2)
        .sheet(isPresented: $choosingPhoto){
            VStack{
                Button(action: {
                    showingCamera = true
                }, label: {
                    Text("Take photo")
                })
                .fullScreenCover(isPresented: $showingCamera, content: {
                    CameraView(image: $selectImage)
                        .onDisappear {
                            choosingPhoto = false
                        }
                        .ignoresSafeArea(.all)
                })
                PhotosPicker(selection: $selectedItem, matching: .images, photoLibrary: .shared()){
                    Text("Select photo")
                        .font(.headline)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                }
            }
            .presentationDetents([.medium])
            .presentationDragIndicator(.visible)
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
                }
            }
        }
    }
}
#Preview{
     ProfileStaffView()
        .environmentObject(LanguageManager.shared)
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

