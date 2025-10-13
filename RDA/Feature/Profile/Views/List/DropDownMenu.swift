import SwiftUI

struct DropDownMenu<Content: View>: View {
    @Binding var isExpanded: Bool
    @Binding var hint: String
    let content: () -> Content
    var body: some View {
        DisclosureGroup(hint, isExpanded: $isExpanded) {
            content()
        }
        .padding(.horizontal)
    }
}

#Preview {
    ContentView()
        .environmentObject(LanguageManager.shared)
}
