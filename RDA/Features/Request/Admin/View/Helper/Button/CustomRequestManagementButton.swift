//
//  CustomRequestManagementButton.swift
//  RDA
//
//  Created by Eang Kimlong on 10/20/25.
//

import SwiftUI

struct CustomRequestManagementButton: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme

    let iconUrl: String
    let title: String
    var color: Color = .prime
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.2))
                        .frame(width: 30, height: 30)
                    Image(systemName: iconUrl)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.white)
                }
                Text(languageManager.localizedString(forKey: title))
                    .font(.custom(languageManager.getFont(), size: 15))
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(color)
            )
            .shadow(color: color.opacity(0.35), radius: 6, x: 0, y: 3)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    HStack(spacing: 12) {
        CustomRequestManagementButton(iconUrl: "xmark", title: "Reject", color: .error) {}
        CustomRequestManagementButton(iconUrl: "checkmark", title: "Approve", color: .prime) {}
    }
    .padding()
    .environmentObject(LanguageManager.shared)
}
