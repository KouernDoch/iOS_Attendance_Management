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
        VStack(alignment: .leading, spacing: 10){
            Text(languageManager.localizedString(forKey: label))
                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                .fontWeight(.medium)
            ZStack(alignment: .topTrailing) {
                HStack{
                    if(isViewOnly){
                        VStack(alignment: .leading){
                            if(colorScheme == .dark){
                                Text(briefReasonPlaceholder)
                                    .foregroundStyle(.white)
                                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                                    .fontWeight(.medium)
                                    .frame(maxWidth: .infinity, maxHeight: 150, alignment: .topLeading)
                            }else {
                                Text(briefReasonPlaceholder)
                                    .foregroundStyle(.gray)
                                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                                    .fontWeight(.medium)
                                    .frame(maxWidth: .infinity, maxHeight: 150, alignment: .topLeading)
                            }
                            Spacer()
                        }
                        .frame(width: .infinity, height: height)
                        .padding()
                        .cornerRadius(10)
                        .allowsHitTesting(false)
                    } else{
                        ZStack(alignment: .topLeading) {
                            TextEditor(text: Binding(
                                get: { briefReason },
                                set: { newValue in
                                    
                                        briefReason = newValue
                                }
                            ))
                            .onSubmit {
                                hideKeyboard()
                            }
                            .focused($isFocused)
                            .foregroundStyle(colorScheme == .dark ? .white : .gray)
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                            .fontWeight(.medium)
                            .scrollContentBackground(.hidden)
                            .padding()
                            .frame(height: 150)
                            .cornerRadius(10)
                            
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
                                .padding()
                                .allowsHitTesting(false)
                            }
                        }
                    }
                    
                }
                .background(.thinMaterial)
                .cornerRadius(10)
            }
        }
    }
}

//#Preview {
//    @State var test: String = ""
//    NavigationView{
//        TextEditField(label: "Brief Reason", briefReasonPlaceholder: "I kindly request to attend my thesis defense thesis defense thesis defense thesis defense.", briefReason: $test)
//            .environmentObject(LanguageManager.shared)
//    }
//}
