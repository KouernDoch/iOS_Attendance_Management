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
        if isPresented {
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
                .background(.ultraThinMaterial)
                HStack {
                    Spacer()
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            isPresented = false
                            isSelectedTime = true
                        }
                    }) {
                        Text(languageManager.localizedString(forKey: "Done"))
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                            .foregroundColor(.prime)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(.clear)
                            .clipShape(.capsule)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 8)
                .background(.ultraThinMaterial)
            }
            .frame(width: 310)
            .background(.ultraThinMaterial.opacity(0.1))
            .cornerRadius(12)
            //.shadow(radius: 8, x: 0, y: 4)
            .transition(.move(edge: .top).combined(with: .opacity))
        }
    }
}

//#Preview {
//    TimePickerPopup(isPresented: .constant(true), selectedTime: .constant(Date()))
//        .environmentObject(LanguageManager.shared)
//}
