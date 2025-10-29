

import SwiftUI

struct SuccessView: View {
    var currentAction: ActionType
    var onDone: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(.green)

            Text(currentAction == .checkIn ? "Checked In Successfully!" : "Checked Out Successfully!")
                .font(.title2)
                .fontWeight(.semibold)
                .multilineTextAlignment(.center)

            Text(formatDateTime(Date()))
                .font(.subheadline)
                .foregroundColor(.secondary)

            Button(action: onDone) {
                Text("done")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 30)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.blue)
                    )
            }
            
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
                .shadow(radius: 10)
        )
    }
    

}

#Preview {
    ContentView()
        .environmentObject(LanguageManager.shared)
}
