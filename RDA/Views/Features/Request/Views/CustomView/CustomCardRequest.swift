//
//  CustomCardRequest.swift
//  RDA
//
//  Created by Eang Kimlong on 10/15/25.
//

import SwiftUI
import Foundation

struct CustomRequestCard: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    var body: some View {
        HStack(spacing: 0){
            VStack(alignment: .leading, spacing: 10){
                VStack(alignment: .leading, spacing: 5){
                    HStack{
                        Text(languageManager.localizedString(forKey: "Overtime Request"))
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                            .foregroundStyle(.primary)
                            .bold()
                        Spacer()
                        Button(action:{
                            
                        }){
                            Text(languageManager.localizedString(forKey: "Approved"))
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption2).pointSize))
                                .bold()
                                .padding(5)
                                .padding(.horizontal,3)
                                .overlay{
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(.prime.opacity(0.1))
                                        .stroke(Color("Prime"), lineWidth: 1)
                                }
                        }
                    }
                    Text(languageManager.localizedString(forKey: "Finish Design UI Figma Home Screen page"))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption2).pointSize))
                        .foregroundStyle(.gra)
                        .lineLimit(1)
                }
                HStack{
                    HStack{
                        Image(systemName: "calendar")
                            .foregroundStyle(.secon)
                        Text(languageManager.localizedString(forKey: "10 Dec 2025"))
                            .foregroundStyle(.gra)
                    }
                    HStack{
                        Image(systemName: "gauge.with.needle")
                            .foregroundStyle(.secon)
                        Text(languageManager.localizedString(forKey: "10 Dec 2025"))
                            .foregroundStyle(.gra)
                    }
                }
                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption2).pointSize))
            }
            .padding()
            .padding(.leading, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                ZStack(alignment: .leading){
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color.white)
                    Rectangle()
                        .fill(.secon)
                        .frame(width: 14)
                        .clipShape(.rect(topLeadingRadius: 14, bottomLeadingRadius: 14))
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .shadow(radius: 1)
        }
        .padding(.vertical, 2)
    }
}

#Preview {
    CustomRequestCard()
        .environmentObject(LanguageManager.shared)
        .background(.red)
}
