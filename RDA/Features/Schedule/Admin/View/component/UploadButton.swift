import SwiftUI
import UniformTypeIdentifiers

struct UploadButton: View {
    @EnvironmentObject var languageManager: LanguageManager
    @ObservedObject var scheduleViewModel: ScheduleViewModel
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Button(action: {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.7, blendDuration: 0.1)) {
                    scheduleViewModel.isPopup.toggle()
                }
            }){
                Capsule()
                    .fill(.secon)
                    .frame(width: 50, height: 50)
                    .overlay{
                        Image(systemName: scheduleViewModel.isPopup ? "multiply" :"plus")
                            .frame(width: 15, height: 15, alignment: .center)
                            .foregroundColor(.white)
                            .rotationEffect(.degrees(scheduleViewModel.isPopup ? 45 : 0))
                    }
                    .scaleEffect(scheduleViewModel.isPopup ? 1.1 : 1.0)
                    .shadow(radius: scheduleViewModel.isPopup ? 8 : 4, x: 0, y: scheduleViewModel.isPopup ? 4 : 2)
            }
            .padding(.trailing, 16)
            .padding(.bottom, 55)
            .animation(.spring(response: 0.4, dampingFraction: 0.7), value: scheduleViewModel.isPopup)
            
                    
            if scheduleViewModel.isPopup {
                
                // or click out side hidden popup
                Color.black.opacity(0.001)
                            .ignoresSafeArea()
                            .onTapGesture {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                    scheduleViewModel.isPopup = false
                                }
                            }
                
                VStack(spacing: 10) {
                    Button(action: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            scheduleViewModel.isPopup = false
                            scheduleViewModel.showFileImporter = true
                        }
                    }) {
                        HStack(spacing: 12) {
                            Image("document-text")
                                .foregroundColor(.white)
                                .frame(width: 20, height: 20)
                                .padding()
                                .background(.prime)
                                .clipShape(.capsule)
                                .scaleEffect(scheduleViewModel.isPopup ? 1.0 : 0.8)
                            
                            Text(languageManager.localizedString(forKey: "upload_excel"))
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                                .bold()
                                .foregroundColor(.prime)
                            Spacer()
                        }
                        .frame(width: 240)
                        .padding(6)
                        .background(.white)
                        .clipShape(.capsule)
                        .shadow(radius: 4, x: 0, y: 2)
                    }
                    .transition(.asymmetric(
                        insertion: .scale(scale: 0.8)
                            .combined(with: .opacity)
                            .combined(with: .offset(y: 20))
                            .animation(.spring(response: 0.5, dampingFraction: 0.8)
                                .delay(0.1)),
                        removal: .scale(scale: 0.8)
                            .combined(with: .opacity)
                            .combined(with: .offset(y: 20))
                            .animation(.spring(response: 0.3, dampingFraction: 0.8))
                    ))
                }
                .padding(.trailing, 16)
                .offset(y: -120)
                .transition(.asymmetric(
                    insertion: .scale(scale: 0.9)
                        .combined(with: .opacity)
                        .combined(with: .offset(y: 20)),
                    removal: .scale(scale: 0.9)
                        .combined(with: .opacity)
                        .combined(with: .offset(y: 20))
                ))
            }
            
        }
        .background {
            Color.clear
                .frame(width: 0, height: 0)
                .fileImporter(
                    isPresented: $scheduleViewModel.showFileImporter,
                    allowedContentTypes: [
                        UTType(filenameExtension: "xlsx") ?? .spreadsheet
                    ],
                    allowsMultipleSelection: false
                ) { result in
                    scheduleViewModel.handleFileImport(result)
                }
        }
    }
}
