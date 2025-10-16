import SwiftUI

struct DropDownMenu<Content: View>: View {
    @Binding var isExpanded: Bool
    var hint: String
    var icon: String
    let content: () -> Content
    var body: some View {
        DisclosureGroup(isExpanded: $isExpanded) {
            content()
        }label: {
            HStack{
                Image(systemName: icon)
                Text(hint)
            }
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
                        .font(.caption2)
                        .foregroundStyle(Color.gra)
                        .rotationEffect(.degrees(configuration.isExpanded ? 90 : 0))
                }
                .contentShape(Rectangle())
                .opacity(0.5)
            }
            .buttonStyle(PlainButtonStyle())

            if configuration.isExpanded {
                configuration.content
            }
        }
    }
}
