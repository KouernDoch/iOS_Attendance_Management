//
//  TextEditField.swift
//  RDA
//
//  Created by Eang Kimlong on 10/16/25.
//

import SwiftUI

struct TextEditField: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) private var dismiss
    
    let label: String
    var briefReasonPlaceholder: String
    @Binding var briefReason: String
    var isViewOnly: Bool = false
    var height: CGFloat = 150
    @FocusState var isFocused: Bool
    
    
    @State private var showValidationError: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(languageManager.localizedString(forKey: label))
                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                .fontWeight(.medium)
            
            ZStack(alignment: .topTrailing) {
                HStack {
                    if isViewOnly {
                        VStack(alignment: .leading) {
                            if colorScheme == .dark {
                                Text(briefReasonPlaceholder)
                                    .foregroundStyle(.white)
                                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                                    .fontWeight(.medium)
                                    .frame(maxWidth: .infinity, maxHeight: 150, alignment: .topLeading)
                            } else {
                                Text(briefReasonPlaceholder)
                                    .foregroundStyle(.gray)
                                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                                    .fontWeight(.medium)
                                    .frame(maxWidth: .infinity, maxHeight: 150, alignment: .topLeading)
                            }
                            Spacer()
                        }
                        .frame(height: height)
                        .padding()
                        .cornerRadius(10)
                        .allowsHitTesting(false)
                    } else {
                        ZStack(alignment: .topLeading) {
                            TextEditor(text: Binding(
                                get: { briefReason },
                                set: { newValue in
                                    briefReason = newValue
                                }
                            ))
                            .onSubmit {
                                validateReason()
                            }
                            .focused($isFocused)
                            .foregroundStyle(colorScheme == .dark ? .white : .gray)
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                            .fontWeight(.medium)
                            .scrollContentBackground(.hidden)
                            .frame(height: height)
                            .padding(.vertical,9)
                            .padding(.horizontal,7)
                            .cornerRadius(10)
                            .background(
                                
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke((showValidationError && !briefReason.isEmpty) ? Color.red : Color.clear, lineWidth: 2)
                            )
                            .overlay(
                                
                                Group {
                                    if (showValidationError && !briefReason.isEmpty){
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(Color.red.opacity(0.15))
                                    }
                                }
                            )
                            
                            
                            if briefReason.isEmpty {
                                VStack {
                                    HStack {
                                        Text(languageManager.localizedString(forKey: briefReasonPlaceholder))
                                            .foregroundColor(colorScheme == .dark ? .white : .gray)
                                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                                            .fontWeight(.medium)
                                        Spacer()
                                    }
                                    Spacer()
                                }
                                .padding(.horizontal ,10)
                                .padding(.vertical,14)
                                .allowsHitTesting(false)
                            }
                        }
                    }
                }
                .background(
                    (colorScheme == .light ? Color.gray.opacity(0.13) : Color.white.opacity(0.05))
                )
                .overlay {
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(
                            (colorScheme == .light ? Color.clear : Color.gray.opacity(0.6)),
                            lineWidth: 1
                        )
                }
                .cornerRadius(10)
            }
            
            
            if (showValidationError && !briefReason.isEmpty) {
                HStack(spacing: 6) {
                    Image(systemName: "exclamationmark.circle.fill")
                        .foregroundColor(.red)
                    Text("Reason must be at least 10 characters.")
                        .foregroundColor(.red)
                        .font(.footnote)
                        .fontWeight(.medium)
                }
                .transition(.opacity)
                .animation(.easeInOut, value: showValidationError)
            }
        }
        .onChange(of: briefReason) { newValue, _ in
            if briefReason.isEmpty {
                
            } else{
                validateReason()
            }
        }
    }
        
    
    private func validateReason() {
        if briefReason.count < 10 || briefReason.count >= 250 {
            withAnimation {
                showValidationError = true
            }
        } else {
            withAnimation {
                showValidationError = false
            }
        }
    }
}

//#Preview {
//    @State var test: String = ""
//    NavigationView {
//        VStack {
//            TextEditField(
//                label: "Brief Reason",
//                briefReasonPlaceholder: "Enter your reason...",
//                briefReason: $test
//            )
//            .environmentObject(LanguageManager.shared)
//            
//            Button("Submit") {
//                // Simulate submission
//                // Could trigger validation externally if needed
//            }
//            .buttonStyle(.borderedProminent)
//            .padding(.top)
//        }
//        .padding()
//    }
//}
