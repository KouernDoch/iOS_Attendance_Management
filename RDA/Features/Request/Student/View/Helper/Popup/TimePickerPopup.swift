//
//  TimePickerPopup.swift
//  RDA
//
//  Created by Eang Kimlong on 10/15/25.
//

import SwiftUI
import Foundation

struct TimePickerPopup: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    
    @Binding var isPresented: Bool
    @Binding var selectedTime: Date
    @Binding var isSelectedTime: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            DatePicker(
                languageManager.localizedString(forKey: "Select Time"),
                selection: $selectedTime,
                displayedComponents: [.hourAndMinute]
            )
            .datePickerStyle(.wheel)
            .foregroundColor(colorScheme == .light ? Color.black : Color.white)
            .labelsHidden()
            .padding(.horizontal, 8)
            .background(colorScheme == .light ? Color(.white) : Color(.systemGray4))
            
            HStack {
                Spacer()
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        isPresented = false
                        isSelectedTime = true
                    }
                }) {
                    Text(languageManager.localizedString(forKey: "Done"))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                        .foregroundColor(.prime)
                        .padding()
                }
            }
            .background(colorScheme == .light ? Color(.white) : Color(.systemGray4))
        }
        .cornerRadius(16)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(colorScheme == .light ? Color.acc.opacity(0.5) : Color.white.opacity(0.5), lineWidth: 1)
                )
    }
}

#Preview {
    SetRule()
        .environmentObject(LanguageManager.shared)
}
