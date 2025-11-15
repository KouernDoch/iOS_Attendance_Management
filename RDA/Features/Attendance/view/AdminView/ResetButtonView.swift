//
//  ResetButtonView.swift
//  RDA
//
//  Created by sovanara  on 17/10/25.
//
import SwiftUI

enum ResetType {
    case role
    case dateRange
    case department
    case status
}

struct ResetButtonView: View {
    let geometry: GeometryProxy
    let resetType: ResetType
    let onReset: () -> Void
    
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    
    var body: some View {
        Button(action: onReset) {
            Text(languageManager.localizedString(forKey: "reset"))
                .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.035))
                .foregroundColor(.prime)
                .underline()
        }
    }
}
