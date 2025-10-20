//
//  Untitled.swift
//  RDA
//
//  Created by Eang Kimlong on 10/15/25.
//

import SwiftUI
import Foundation
struct CustomTab: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @Binding var tabState: String
    let tabName: String
    
    @State private var isPressed = false
    @State private var isHovered = false
    
    private var isSelected: Bool {
        tabState == tabName
    }
    
    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                tabState = tabName
            }
        }){
            Text(languageManager.localizedString(forKey: tabName))
                .font(.custom(languageManager.getFont(), size: 13))
                .fontWeight(isSelected ? .semibold : .medium)
                .foregroundColor(isSelected ? .black : .gray)
                .padding(.vertical, 15)
                .padding(.horizontal, 30)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(isSelected ? Color.white : Color.clear)
                        .shadow(
                            color: isSelected ? .black.opacity(0.1) : .clear,
                            radius: isSelected ? 4 : 0,
                            x: 0,
                            y: isSelected ? 2 : 0
                        )
                )
                .scaleEffect(isPressed ? 0.95 : (isHovered ? 1.02 : 1.0))
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isSelected)
                .animation(.spring(response: 0.2, dampingFraction: 0.8), value: isPressed)
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isHovered)
        }
        .buttonStyle(PlainButtonStyle())
        .onTapGesture {
            // Handle tap with haptic feedback
            let impactFeedback = UIImpactFeedbackGenerator(style: .light)
            impactFeedback.impactOccurred()
        }
        .onLongPressGesture(minimumDuration: 0, maximumDistance: .infinity, pressing: { pressing in
            withAnimation(.easeInOut(duration: 0.1)) {
                isPressed = pressing
            }
        }, perform: {})
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if !isPressed {
                        withAnimation(.easeInOut(duration: 0.1)) {
                            isPressed = true
                        }
                    }
                }
                .onEnded { _ in
                    withAnimation(.easeInOut(duration: 0.1)) {
                        isPressed = false
                    }
                }
        )
    }
}

#Preview {
    HStack(spacing: 5) {
        CustomTab(tabState: .constant("Leave"), tabName: "Leave")
        CustomTab(tabState: .constant("Leave"), tabName: "Permission")
        CustomTab(tabState: .constant("Leave"), tabName: "Overtime")
    }
    .padding(4)
    .background(Color("Background"))
    .cornerRadius(12)
    .shadow(radius: 3)
    .environmentObject(LanguageManager.shared)
}
