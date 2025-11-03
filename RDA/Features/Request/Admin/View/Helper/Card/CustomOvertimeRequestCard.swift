//
//  CustomOvertimeRequestCard.swift
//  RDA
//
//  Created by Eang Kimlong on 10/21/25.
//

import SwiftUI

struct CustomOvertimeRequestCard : View {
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
                    .frame(width: 70, height: 70)
                    .clipShape(.capsule)
//                    .overlay{
//                        Capsule()
//                            .stroke(Color(color),style: StrokeStyle(lineWidth: 1.5))
//                    }
            }
            Rectangle()
                .frame(width: 2.5, height: 90)
                .foregroundStyle(color)
                .cornerRadius(15)
            VStack(alignment: .leading, spacing: 10){
                HStack{
                    Text(languageManager.localizedString(forKey: name))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                        .foregroundStyle(.blac)
                        .bold()
                }
                HStack{
//                    Image(systemName: "calendar")
//                        .foregroundStyle(.secon)
//                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption2).pointSize))
                    Text(languageManager.localizedString(forKey: decs))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                        .foregroundStyle(colorScheme == .dark ? .white : .gray)
                        .lineLimit(1)
                }
                HStack{
                    HStack{
                        Image(systemName: "calendar")
                            .foregroundStyle(.secon)
                        Text(languageManager.localizedString(forKey: date))
                            .foregroundStyle(colorScheme == .dark ? .white : .gray)
                    }
                    HStack{
                        Image(systemName: "gauge.with.needle")
                            .foregroundStyle(.secon)
                        Text(languageManager.localizedString(forKey: time))
                            .foregroundStyle(colorScheme == .dark ? .white : .gray)
                    }
                }
                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption1).pointSize))
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            ZStack(alignment: .leading){
                RoundedRectangle(cornerRadius: 15)
                    .fill(Color.whi.opacity(0.15))
            }
        )
        .overlay{
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color(colorScheme == .dark ? color : .clear),style: StrokeStyle(lineWidth: 1))
        }
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(radius: 1)
        
    }
}

#Preview {
    CustomOvertimeRequestCard()
        .environmentObject(LanguageManager.shared)
        .preferredColorScheme(.dark)
}
