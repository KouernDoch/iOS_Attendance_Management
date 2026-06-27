import SwiftUI
struct DropDownContent: View {
    @State var policy: [RuleModelPolicyItem]?
    var body: some View {
        VStack(spacing: 16){
            if let items = policy{
                ForEach(items, id: \.icon) { policy in
                    PolicyContent(icon: policy.icon , content: policy.content)
                }
            }
        }
        .opacity(0.6)
        .padding(12)
        .overlay{
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.gra)
        }
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}
