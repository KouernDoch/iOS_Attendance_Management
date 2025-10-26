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
            .labelsHidden()
            .padding(.horizontal, 8)
            .padding(.top, 8)
            .background(.thinMaterial)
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
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(.clear)
                        .clipShape(.capsule)
                }
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 8)
            .background(.thinMaterial)
        }
    }
}

#Preview {
    TimePickerPopup(isPresented: .constant(true), selectedTime: .constant(Date()), isSelectedTime: .constant(false))
        .environmentObject(LanguageManager.shared)
}
