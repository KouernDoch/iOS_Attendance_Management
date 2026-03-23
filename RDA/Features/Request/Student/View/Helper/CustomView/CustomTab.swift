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
    @Binding var selectedTab: String
    let tabName: String
    
    @State private var isPressed = false
    @State private var isHovered = false
    
    private var isSelected: Bool {
        selectedTab == tabName
    }
    
    var body: some View {
        Button(action: {
                    let impactFeedback = UIImpactFeedbackGenerator(style: .light)
                    impactFeedback.impactOccurred()
                    
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        selectedTab = tabName
                    }
                }) {
                    Text(languageManager.localizedString(forKey: tabName))
                        .font(.custom(languageManager.getFont(), size: 13))
                        .fontWeight(isSelected ? .semibold : .regular)
                        .foregroundColor(isSelected ? .blue : .gray)
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity)
                        .background(
                            ZStack {
                                if isSelected {
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(Color.white)
                                        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
                                }
                            }
                        )
                        .scaleEffect(isPressed ? 0.96 : 1)
                }
                .buttonStyle(.plain)
                .onLongPressGesture(
                    minimumDuration: 0,
                    maximumDistance: .infinity,
                    pressing: { pressing in
                        withAnimation(.easeInOut(duration: 0.1)) {
                            isPressed = pressing
                        }
                    },
                    perform: {}
                )
            }
        }


#Preview {
    RequestView(role: .admin)
        .environmentObject(LanguageManager.shared)
}
