//
//  CustomOvertimeCard.swift
//  RDA
//
//  Created by Eang Kimlong on 10/20/25.
//

import SwiftUI

struct CustomOvertimeCard : View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    var name: String = "N Chetra"
    var startTime : String = "08:00 AM"
    var endTime : String = "12:00 PM"
    var date : String = "10 Dec, 2025"
    var member : String = "5/10"
    @State private var status : Status = .rejected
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
        HStack(spacing: 20){
            Rectangle()
                .frame(width: 3.5, height: 100)
                .foregroundStyle(color)
                .cornerRadius(15)
            HStack(spacing: 35){
                VStack(alignment: .leading, spacing: 10){
                    
                    Text(languageManager.localizedString(forKey: "Stand By Instructor"))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption2).pointSize))
                        .foregroundStyle(.gra)
                    Text(languageManager.localizedString(forKey: name))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                        .foregroundStyle(.blac)
                        .bold()
                    Text(languageManager.localizedString(forKey: "Start from"))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption2).pointSize))
                        .foregroundStyle(.gra)
                    Text(languageManager.localizedString(forKey: startTime))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                        .foregroundStyle(.blac)
                        .bold()
                }
                VStack(alignment: .leading, spacing: 10){
                    
                    Text(languageManager.localizedString(forKey: "Date"))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption2).pointSize))
                        .foregroundStyle(.gra)
                    Text(languageManager.localizedString(forKey: date))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                        .foregroundStyle(.blac)
                        .bold()
                    Text(languageManager.localizedString(forKey: "End at"))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption2).pointSize))
                        .foregroundStyle(.gra)
                    Text(languageManager.localizedString(forKey: endTime))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                        .foregroundStyle(.blac)
                        .bold()
                }
                
                VStack(alignment: .leading, spacing: 10){
                    Text(languageManager.localizedString(forKey: "Member"))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption2).pointSize))
                        .foregroundStyle(.gra)
                    Text(languageManager.localizedString(forKey: member))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                        .foregroundStyle(.blac)
                        .bold()
                    Text(languageManager.localizedString(forKey: "Status"))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption2).pointSize))
                        .foregroundStyle(.gra)
                    
                    Button(action:{
                        status = status == .approved ? .rejected : .approved
                    }){
                        Text(languageManager.localizedString(forKey: status.rawValue))
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                            .foregroundStyle(color)
                            .bold()
//                            .padding(5)
//                            .padding(.horizontal,3)
//                            .overlay{
//                                RoundedRectangle(cornerRadius: 10)
//                                    .fill(color.opacity(0.1))
//                                    .stroke(Color(color), lineWidth: 1)
//                            }
                    }
                    
//                    Text(languageManager.localizedString(forKey: status.rawValue))
//                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
//                        .foregroundStyle(color)
//                        .bold()
                }
            }
        }
//        .padding(.vertical, 10)
//        .padding(.horizontal)
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            ZStack(alignment: .leading){
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.white)
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(radius: 0.2)
    }
}


#Preview {
    CustomOvertimeCard()
        .environmentObject(LanguageManager.shared)
}
