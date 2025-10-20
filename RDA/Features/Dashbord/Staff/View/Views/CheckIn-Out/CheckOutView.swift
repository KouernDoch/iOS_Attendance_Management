import SwiftUI


struct CheckOutInfoView: View {
    var geo: GeometryProxy
    var checkInTime: Date?
    var checkOutTime: Date?
    
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        VStack(spacing: 0) {
            Group{
                checkInOutInfoCard(
                    icon: "Check-In",
                    title: "Check Out",
                    time: checkOutTime,
                    geo: geo,
                    colorScheme: colorScheme
                )
            }
            .frame(width: geo.size.width * 0.38, alignment: .leading)
            .padding()
            .background(Color.whi)
            .cornerRadius(10)
            .overlay {
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
            }
        }
    }

}


#Preview {
    StudentHome()
        .environmentObject(LanguageManager.shared)
}
