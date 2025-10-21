//
//  CustomAdminRequestCard.swift
//  RDA
//
//  Created by Eang Kimlong on 10/20/25.
//

import SwiftUI

struct CustomAdminRequestCard: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    var name: String = "N Chetra"
    var title: String = "Overtiem Request"
    var decs: String = "Finish Design UI Screen page"
    var imageProfile: String = "student3"
    var time : String = "12:00 PM"
    var date : String = "10 Dec, 2025"
    var role : String = "student"
    var status : Status = .rejected
    var color: Color {
        switch status {
        case .approved:
            return .prime
        case .rejected:
            return .error
        case .pending:
            return .warning
        }
    }
    var body: some View {
        HStack(spacing: 15){
            VStack(spacing: 10){
                Image(imageProfile)
                    .resizable()
                    .frame(width: 60, height: 60)
                    .clipShape(.capsule)
                Text(languageManager.localizedString(forKey: name))
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption2).pointSize))
                    .foregroundStyle(.blac)
            }
            Rectangle()
                .frame(width: 4, height: 100)
                .foregroundStyle(color)
                .cornerRadius(15)
            VStack(alignment: .leading, spacing: 15){
                VStack(alignment: .leading, spacing: 10){
                    HStack{
                        Text(languageManager.localizedString(forKey: title))
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                            .foregroundStyle(.blac)
                            .bold()
                        Spacer()
                        Button(action:{
                            
                        }){
                            Text(languageManager.localizedString(forKey: status.rawValue))
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption2).pointSize))
                                .foregroundStyle(color)
                                .bold()
                                .padding(5)
                                .padding(.horizontal,3)
                                .overlay{
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(color.opacity(0.1))
                                        .stroke(Color(color), lineWidth: 1)
                                }
                        }
                    }
                    Text(languageManager.localizedString(forKey: decs))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption2).pointSize))
                        .foregroundStyle(.gra)
                        .lineLimit(1)
                }
                HStack{
                    HStack{
                        Image(systemName: "calendar")
                            .foregroundStyle(.secon)
                        Text(languageManager.localizedString(forKey: date))
                            .foregroundStyle(.gra)
                    }
                    HStack{
                        Image(systemName: "gauge.with.needle")
                            .foregroundStyle(.secon)
                        Text(languageManager.localizedString(forKey: time))
                            .foregroundStyle(.gra)
                    }
                    Spacer()
                    Text(languageManager.localizedString(forKey: role))
                        .foregroundStyle(.gra)
                        
                }
                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption2).pointSize))
            }
        }
        .padding(.vertical, 10)
        .padding(.horizontal)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            ZStack(alignment: .leading){
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.white)
//                    Rectangle()
//                        .fill(.secon)
//                        .frame(width: 14)
//                        .clipShape(.rect(topLeadingRadius: 14, bottomLeadingRadius: 14))
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(radius: 1)
    }
}

#Preview {
    CustomAdminRequestCard()
        .padding()
        .environmentObject(LanguageManager.shared)
        //.background(.red)
}
