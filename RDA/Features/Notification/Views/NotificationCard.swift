import SwiftUI
import Kingfisher

struct NotificationCard: View {
    @EnvironmentObject var languageManager: LanguageManager
    var description: String
    var userName: String
    var userProfile: String
    var timeStemp: String
    var isRead: Bool
    
    var body: some View {
        HStack{
            HStack{
                KFImage(URL(string: userProfile))
                    .placeholder {
                        ProgressView()
                    }
                    .cancelOnDisappear(true)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 45, height: 45)
                    .clipShape(Circle())
            }
            VStack(alignment: .leading){
                HStack{
                    Text(userName)
                        .font(.custom(languageManager.getFont(), size: 14))
                        .fontWeight(.semibold)
                        
                    Spacer()
                    Text("\(timeStemp) hour ago")
                        .font(.custom(languageManager.getFont(), size: 12))
                        .foregroundStyle(.gra)
                }
                Text(description)
                    .lineLimit(2)
                    .font(.custom(languageManager.getFont(), size: 12))
                    .foregroundStyle(.gra)
            }
        }
        .padding()
        .background(isRead ? .background : .secon.opacity(0.1))
        .cornerRadius(8)
    }
}
