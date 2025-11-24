
import SwiftUI
import Foundation

struct EmptyDataView : View {
    @EnvironmentObject var languageManager : LanguageManager
    var geo: GeometryProxy
    
    var body: some View {
        VStack{
            HStack{
                Spacer()
                Image("empty_excel")
                    .resizable()
                    .frame(width: geo.size.width*0.25 , height: geo.size.height*0.13)
                Spacer()
            }
            VStack(spacing: 10){
                Text(languageManager.localizedString(forKey: "oops_no_data"))
                    .font(.custom(languageManager.getFont(),
                                  size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                    .fontWeight(.semibold)
                Text(languageManager.localizedString(forKey: "data_will_appear_once_items_added"))
                    .font(.custom(languageManager.getFont(),
                                  size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
            }
            Spacer()
        }
    }
}
