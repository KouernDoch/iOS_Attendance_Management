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
                        TextEditor(text: $briefReason)
                            .foregroundStyle(.gray)
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption1).pointSize))
                            .frame(height: 150)
                            .overlay{
                                VStack {
                                    
                                    HStack {
                                        Text(languageManager.localizedString(forKey: briefReason.isEmpty ? briefReasonPlaceholder : briefReason))
                                            .foregroundColor(.gray)
                                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption1).pointSize))
                                        Spacer()
                                        
                                    }
                                    
                                    Spacer()
                                }
                                .padding()
                                .background(.thinMaterial)
                                .cornerRadius(15)
                                .allowsHitTesting(false)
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
    TextEditField(label: "Brief Reason", briefReasonPlaceholder: "", briefReason: .constant(""))
        .environmentObject(LanguageManager.shared)
}
