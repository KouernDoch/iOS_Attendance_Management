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
                VStack(spacing: 0){
                    
                    // Date Picker
                    DatePicker(
                        languageManager.localizedString(forKey: "Select Date"),
                        selection: $selectedDate,
                        in: Date()..., // Disable past dates
                        displayedComponents: [.date]
                    )
                    .datePickerStyle(.graphical)
                    .labelsHidden()
                    .onChange(of: selectedDate) { oldValue, newValue in
                        // Ensure selected date is not in the past
                        if newValue < Date() {
                            selectedDate = Date()
                        }
                    }
                    .padding(16)
                    HStack {
                        Spacer()
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.25)) {
                                isPresented = false
                            }
                        }) {
                            Text(languageManager.localizedString(forKey: "Done"))
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                                .foregroundColor(.prime)
                                .padding(.horizontal, 20)
                                .clipShape(.capsule)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 12)
                }
                .frame(width: 360)
                .background(.ultraThinMaterial)
                .cornerRadius(16)
                .shadow(radius: 3, x: 0, y: 2)
                .transition(.asymmetric(
                    insertion: .scale(scale: 0.9)
                        .combined(with: .opacity)
                        .combined(with: .offset(y: -20)),
                    removal: .scale(scale: 0.9)
                        .combined(with: .opacity)
                        .combined(with: .offset(y: -20))
                ))
            }
        }
        .animation(.easeInOut(duration: 0.3), value: isPresented)
    }
}

#Preview {
    DatePickerPopup(isPresented: .constant(true), selectedDate: .constant(Date()))
        .environmentObject(LanguageManager.shared)
}
