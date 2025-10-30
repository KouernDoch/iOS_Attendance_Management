import SwiftUI

struct DropDownMenu<Content: View>: View {
    @Binding var isExpanded: Bool
    var hint: String
    var icon: String
    var policyInfo: String
    let content: () -> Content
    var body: some View {
        DisclosureGroup(isExpanded: $isExpanded) {
            content()
        }label: {
            ListItem(icon: icon, name: hint, description: policyInfo, size: 36)
        }
        .disclosureGroupStyle(CustomDisclosureGroupStyle())
        .padding(12)
        .background(Color.whi)
        .cornerRadius(12)
        .shadow(radius: 2)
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
                        .font(.caption)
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
