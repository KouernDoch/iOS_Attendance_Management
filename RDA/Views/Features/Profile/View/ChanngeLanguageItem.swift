import SwiftUI
struct ChanngeLanguageItem: View {
    @EnvironmentObject var languageManager: LanguageManager
    var body: some View {
        VStack(alignment: .center, spacing: 16){
            Text("languages")
                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .title1).pointSize))
                .fontWeight(.semibold)
            HStack{
                Text(languageManager.localizedString(forKey: "please_select_a_display_languages"))
                Spacer()
            }
            LanguagePicker()
            Spacer()
        }
        .padding([.horizontal, .top])
            .presentationDetents([.medium])
            .presentationDragIndicator(.visible)
    }
}
