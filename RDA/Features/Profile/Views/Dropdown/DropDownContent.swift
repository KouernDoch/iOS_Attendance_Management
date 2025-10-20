import SwiftUI
struct DropDownContent: View {
    @State var policy: [PolicyItem]
    var body: some View {
        VStack(spacing: 16){
            ForEach(policy) { policy in
                VStack{
                    PolicyContent(icon: policy.icon, content: policy.policyContent)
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
