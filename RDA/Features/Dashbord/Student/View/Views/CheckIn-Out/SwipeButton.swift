

import SwiftUI

struct SwipeButtonView: View {
    @EnvironmentObject var languageManager: LanguageManager

    var currentAction: ActionType
    @Binding var swipeOffset: CGFloat
    var onComplete: () -> Void

    @State private var isDragging = false

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(currentAction == .checkIn ? Color.blue : Color.red)
                .frame(height: 60)

            Text(currentAction == .checkIn ? "Swipe to Check In" : "Swipe to Check Out")
                .foregroundStyle(.white)

            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white)
                .frame(width: 50, height: 50)
                .shadow(radius: 3)
                .offset(x: swipeOffset - 120)
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            isDragging = true
                            let maxOffset = 250.0
                            swipeOffset = min(max(0, value.translation.width), maxOffset)
                        }
                        .onEnded { value in
                            isDragging = false
                            let minSwipeSize = 200.0

                            if swipeOffset >= minSwipeSize {
                                onComplete()
                            } else {
                                withAnimation(.spring()) {
                                    swipeOffset = 0
                                }
                            }
                        }
                )

            Image(systemName: "chevron.right")
                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .title2).pointSize))
                .foregroundColor(currentAction == .checkIn ? .blue : .red)
                .offset(x: swipeOffset - 120)
        }
        .frame(width: 300, height: 60)
    }
}

#Preview {
    ContentView()
        .environmentObject(LanguageManager.shared)
}
