
import SwiftUI

struct CheckInInfoView: View {
    var geo: GeometryProxy
    var checkInTime: Date?
    var checkOutTime: Date?

    var body: some View {
        VStack(spacing: 0) {
            Group{
                checkInOutInfoCard(
                    icon: "checkin",
                    title: "Check In",
                    time: checkInTime,
                    geo: geo
                )
            }
            .frame(width: geo.size.width * 0.38, alignment: .leading)
            .padding()
            .background(Color.white)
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
}
