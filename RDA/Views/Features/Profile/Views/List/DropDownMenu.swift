import SwiftUI

struct DropDownMenu<Content: View>: View {
    @Binding var isExpanded: Bool
    @Binding var hint: String
    let content: () -> Content
    var body: some View {
        DisclosureGroup(hint, isExpanded: $isExpanded) {
            content()
        }
        .disclosureGroupStyle(CustomDisclosureGroupStyle())
    }
}

#Preview {
    ContentView()
        .environmentObject(LanguageManager.shared)
}

struct CustomDisclosureGroupStyle: DisclosureGroupStyle {
    func makeBody(configuration: Configuration) -> some View {
        VStack {
            Button {
                configuration.isExpanded.toggle()
            } label: {
                HStack {
                    configuration.label
                    Spacer()
                    Image(systemName: "chevron.right")
                        .foregroundStyle(Color.gra)
                        .rotationEffect(.degrees(configuration.isExpanded ? 90 : 0))
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(PlainButtonStyle())

            if configuration.isExpanded {
                configuration.content
            }
        }
    }
}
