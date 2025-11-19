import SwiftUI

struct SwipeButtonView: View {
    @EnvironmentObject var languageManager: LanguageManager

    var currentAction: ActionType
    @Binding var swipeOffset: CGFloat
    var onComplete: () -> Void

    @State private var isDragging = false
    @State private var moveGradient = true

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let height = geo.size.height

            let buttonHeight = height * 1
            let handleSize = buttonHeight * 0.83
            let corner = buttonHeight * 0.33

            let maxOffset = width * 0.75
            let minSwipe = width * 0.55
            let initialOffset = -(width * 0.38)

            ZStack {
                RoundedRectangle(cornerRadius: corner)
                    .fill(currentAction == .checkIn ? Color.blue : Color.red)
                    .frame(height: buttonHeight)

                HStack {
                    Rectangle()
                        .overlay {
                            LinearGradient(
                                colors: [.clear, .whi, .clear],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                            .frame(width: width * 0.45)
                            .offset(x: moveGradient ? -width * 0.3 : width * 0.6)
                        }
                        .animation(
                            .linear(duration: 2).repeatForever(autoreverses: false),
                            value: moveGradient
                        )
                        .mask {
                            Text(currentAction == .checkIn ? "Swipe to Check In" : "Swipe to Check Out")
                                .font(.custom(languageManager.getFont(), size: 18))
                                .fontWeight(.semibold)
                        }
                        .onAppear {
                            self.moveGradient.toggle()
                        }
                }

                HStack {
                    ZStack {
                        RoundedRectangle(cornerRadius: corner)
                            .fill(Color.white)
                            .frame(width: handleSize, height: handleSize)
                            .shadow(radius: 3)
                            .offset(x: swipeOffset + initialOffset)
                            .gesture(
                                DragGesture()
                                    .onChanged { value in
                                        isDragging = true
                                        swipeOffset = min(max(0, value.translation.width), maxOffset)
                                    }
                                    .onEnded { value in
                                        isDragging = false

                                        if swipeOffset >= minSwipe {
                                            onComplete()
                                        } else {
                                            withAnimation(.spring()) {
                                                swipeOffset = 0
                                            }
                                        }
                                    }
                            )

                        Image(systemName: "chevron.right")
                            .font(.custom(languageManager.getFont(), size: width * 0.06))
                            .foregroundColor(currentAction == .checkIn ? .blue : .red)
                            .offset(x: swipeOffset + initialOffset)
                    }
                }
            }
            .padding()
        }
        .frame(height: 60)
        .padding(.vertical, 20)
    }
}

#Preview {
    SwipeButtonView(currentAction: .checkIn, swipeOffset: .constant(0)) {
        print("asdsad")
    }
    .environmentObject(LanguageManager.shared)
}
