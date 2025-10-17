import SwiftUI
struct ProfileInformation: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Binding var role: String
    @Binding var imageUrl: String
    @Binding var name: String
    @Binding var email: String
    var body: some View {
        VStack(alignment: .center, spacing: 16){
            HStack{
                VStack(alignment: .leading){
                    Button(action: {}, label: {
                        UserProfile(imageUrl: $imageUrl)
                    })
                    .buttonStyle(CustomButtonStyle())
                }
                VStack(alignment: .leading, spacing: 8){
                    HStack(spacing: 24){
                        Text(name)
                        Text(role)
                            .font(.custom(languageManager.getFont(),
                                          size: UIFont.preferredFont(forTextStyle: .caption1).pointSize))
                            .padding(.vertical, 4)
                            .padding(.horizontal, 8)
                            .background(Color.secon.opacity(0.1))
                            .foregroundStyle(Color.secon)
                            .cornerRadius(8)
                    }
                    Text(email)
                        .foregroundColor(Color.gray)
                        .font(.custom(languageManager.getFont(),
                                      size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                }
                Spacer()
            }
            if role == "admin"{
                List{
                    Image(systemName: "phone")
                }
            }else{
                VStack{
                    Text(languageManager.localizedString(forKey: "student_info"))
                        .font(.custom(languageManager.getFont(),
                                      size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                        .foregroundStyle(Color.secon.opacity(0.9))
                        .padding(8)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.blue.opacity(0.9), lineWidth: 1)
                        )
                }

            }
            
        }
    }
}
#Preview {
    ContentView()
        .environmentObject(LanguageManager.shared)
}
