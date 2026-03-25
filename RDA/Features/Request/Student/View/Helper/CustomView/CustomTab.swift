//
//  CustomTab.swift
//  RDA
//
//  Created by Eang Kimlong on 10/15/25.
//

import SwiftUI
import Foundation

struct CustomTab: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @Binding var selectedTab: String
    let tabName: String

    @Namespace private var underlineNamespace
    @State private var isPressed = false

    private var isSelected: Bool { selectedTab == tabName }

    private let tabIcons: [String: String] = [
        "Leave":      "ipad.and.arrow.forward",
        "Overtime":   "gauge.with.needle",
        "Permission": "text.document"
    ]

    var body: some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            withAnimation(.spring(response: 0.32, dampingFraction: 0.76)) {
                selectedTab = tabName
            }
        } label: {
            VStack(spacing: 0) {
                HStack(spacing: 6) {
                    if let icon = tabIcons[tabName] {
                        Image(systemName: icon)
                            .font(.system(size: 12, weight: isSelected ? .semibold : .regular))
                            .foregroundStyle(isSelected ? Color.secon : Color.secondary)
                    }

                    Text(languageManager.localizedString(forKey: tabName))
                        .font(.custom(languageManager.getFont(), size: 13))
                        .fontWeight(isSelected ? .semibold : .regular)
                        .foregroundStyle(isSelected ? Color.secon : Color.secondary)
                }
                .padding(.vertical, 9)
                .frame(maxWidth: .infinity)
                .contentShape(Rectangle())

                // Animated underline indicator
                ZStack {
                    // Full-width invisible spacer keeps layout stable
                    Rectangle()
                        .fill(Color.clear)
                        .frame(height: 2.5)

                    if isSelected {
                        Capsule()
                            .fill(Color.secon)
                            .frame(height: 2.5)
                            .matchedGeometryEffect(id: "underline", in: underlineNamespace)
                            .padding(.horizontal, 12)
                    }
                }
            }
        }
        .buttonStyle(.plain)
        .scaleEffect(isPressed ? 0.97 : 1.0)
        .onLongPressGesture(
            minimumDuration: 0,
            maximumDistance: .infinity,
            pressing: { pressing in
                withAnimation(.easeInOut(duration: 0.1)) { isPressed = pressing }
            },
            perform: {}
        )
    }
}

#Preview {
    RequestView(role: .admin)
        .environmentObject(LanguageManager.shared)
}
