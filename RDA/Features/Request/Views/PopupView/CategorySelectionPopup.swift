//
//  CategorySelectionPopup.swift
//  RDA
//
//  Created by Eang Kimlong on 10/15/25.
//

import SwiftUI
import Foundation

struct CategorySelectionPopup: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    
    @Binding var isPopup: Bool
    @Binding var selectedCategory: String
    
    let categories = [
        ("Late Check-In", "clock.badge.exclamationmark"),
        ("Leave Early", "clock.badge.checkmark"),
        ("Take Leave", "person.crop.circle"),
        ("Ask Permission", "cross.case"),
        ("Go outside", "exclamationmark.triangle"),
    ]
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
            if isPopup {
                VStack(spacing: 0) {
                    // Category list
                    VStack(spacing: 0) {
                        ForEach(Array(categories.enumerated()), id: \.element.0) { index, category in
                            Button(action: {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    selectedCategory = category.0
                                    isPopup = false
                                }
                            }) {
                                HStack(spacing: 12) {
                                    Image(systemName: category.1)
                                        .foregroundColor(selectedCategory == category.0 ? .prime : .prime)
                                        .frame(width: 20, height: 20)
                                        .padding(8)
                                        .background(selectedCategory == category.0 ? .clear : .prime.opacity(0.1))
                                        .clipShape(.circle)
                                    
                                    Text(languageManager.localizedString(forKey: category.0))
                                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                                        .foregroundColor(selectedCategory == category.0 ? .prime : .primary)
                                    
                                    Spacer()
                                    
                                    if selectedCategory == category.0 {
                                        Image(systemName: "checkmark")
                                            .foregroundColor(.prime)
                                            .font(.system(size: 14, weight: .bold))
                                    }
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .background(.clear)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            if index < categories.count - 1 {
                                Divider()
                                    .padding(.leading, 50)
                            }
                        }
                    }
                    .background(.white)
                }
                .frame(maxWidth: 200)
                .background(.clear)
                .cornerRadius(12)
                .shadow(radius: 8, x: 0, y: 4)
                .offset(x: -20, y: 50) // Position below and slightly to the left of control button
                .transition(.asymmetric(
                    insertion: .scale(scale: 0.9)
                        .combined(with: .opacity)
                        .combined(with: .offset(y: -10)),
                    removal: .scale(scale: 0.9)
                        .combined(with: .opacity)
                        .combined(with: .offset(y: -10))
                ))
            }
        }
        .animation(.easeInOut(duration: 0.3), value: isPopup)
    }
}

#Preview {
    CategorySelectionPopup(
        isPopup: .constant(true),
        selectedCategory: .constant("Late Check-In")
    )
    .environmentObject(LanguageManager.shared)
}
