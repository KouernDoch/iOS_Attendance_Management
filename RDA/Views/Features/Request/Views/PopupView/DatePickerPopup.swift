//
//  DatePickerPopup.swift
//  RDA
//
//  Created by Eang Kimlong on 10/15/25.
//

import SwiftUI
import Foundation

struct DatePickerPopup: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    
    @Binding var isPresented: Bool
    @Binding var selectedDate: Date
    
    var body: some View {
        ZStack {
            if isPresented {
                VStack(spacing: 0) {
                    DatePicker(
                        languageManager.localizedString(forKey: "Select Date"),
                        selection: $selectedDate,
                        displayedComponents: [.date]
                    )
                    .datePickerStyle(.graphical)
                    .labelsHidden()
                    .onChange(of: selectedDate) { oldValue, newValue in
                        // Date automatically updates through binding
                    }
                    .padding(12)
                    .background(.ultraThinMaterial)
                    
//                    HStack {
//                        Spacer()
//                        Button(action: {
//                            withAnimation(.easeInOut(duration: 0.25)) {
//                                isPresented = false
//                            }
//                        }) {
//                            Text(languageManager.localizedString(forKey: "Done"))
//                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
//                                .foregroundColor(.prime)
//                                .padding(.horizontal, 12)
//                                .padding(.vertical, 6)
//                                .background(.clear)
//                                .clipShape(.capsule)
//                        }
//                    }
//                    .padding(.horizontal, 12)
//                    .padding(.bottom, 8)
//                    .background(.ultraThinMaterial)
                }
                .frame(width: 340)
                .background(.ultraThinMaterial)
                .cornerRadius(12)
                .shadow(radius: 8, x: 0, y: 4)
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
    }
}

#Preview {
    DatePickerPopup(isPresented: .constant(true), selectedDate: .constant(Date()))
        .environmentObject(LanguageManager.shared)
}
