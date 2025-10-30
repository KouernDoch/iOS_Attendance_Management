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
    var body: some View {
        VStack(alignment: .leading, spacing: 15){
            Text(languageManager.localizedString(forKey: label))
                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
            ZStack(alignment: .topTrailing) {
                HStack{
                    if(isViewOnly){
                        VStack(alignment: .leading){
                            Text(briefReasonPlaceholder)
                                .foregroundStyle(.gray)
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption1).pointSize))
                                .frame(maxWidth: .infinity, maxHeight: 150, alignment: .topLeading)
                            Spacer()
                        }
                            .frame(width: .infinity, height: height)
                            .padding()
                            .background(.thinMaterial)
                            .cornerRadius(11)
                            .allowsHitTesting(false)
                            
                    } else{
                        ZStack(alignment: .topLeading) {
                            TextEditor(text: Binding(
                                get: { briefReason },
                                set: { newValue in
                                    if newValue.contains("\n") {
                                        let filtered = newValue.replacingOccurrences(of: "\n", with: "")
                                        DispatchQueue.main.async {
                                            briefReason = filtered
                                            isFocused = false
                                        }
                                    } else {
                                        briefReason = newValue
                                    }
                                }
                            ))
                            .onSubmit {
                                hideKeyboard()
                            }
                            .focused($isFocused)
                            .foregroundStyle(.gray)
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption1).pointSize))
                            .scrollContentBackground(.hidden)
                            .padding()
                            .frame(height: 150)
                            .background(.thinMaterial)
                            .cornerRadius(15)
                            
                            // Placeholder on top, only shown when empty
                            if briefReason.isEmpty {
                                VStack {
                                    HStack {
                                        Text(languageManager.localizedString(forKey: briefReasonPlaceholder))
                                            .foregroundColor(.gray)
                                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption1).pointSize))
                                        Spacer()
                                    }
                                    Spacer()
                                }
                                .padding()
                                .background(.thinMaterial)
                                .allowsHitTesting(false)
                            }
                        }
                    }
                    
                }
                .background(.thinMaterial)
                .cornerRadius(15)
            }
        }
    }
}

#Preview {
//    @State var test: String = ""
//    NavigationView{
//        TextEditField(label: "Brief Reason", briefReasonPlaceholder: "ddkkddklslakdkl", briefReason: $test)
//            .environmentObject(LanguageManager.shared)
//    }
}
