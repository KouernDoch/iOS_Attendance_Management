//
//  CustomCardRequest.swift
//  RDA
//
//  Created by Eang Kimlong on 10/15/25.
//

import SwiftUI
import Foundation

//enum Status: String {
//    case approved = "Approved"
//    case rejected = "Rejected"
//    case pending = "Pending"
//}
struct CustomRequestCard: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    var title: String = "Leave Request"
    var desc: String = "Finish Design UI Figma Home Screen page"
    var date: String = "10 Dec 2025"
    var time: String = "2-hours"
    @Binding var status : Status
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
        HStack(spacing: 0){
            VStack(alignment: .leading, spacing: 10){
                VStack(alignment: .leading, spacing: 5){
                    HStack(alignment: .top){
                        Text(languageManager.localizedString(forKey: title))
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                            .foregroundStyle(.blac)
                            .bold()
                        Spacer()
                        Button(action:{
                            status = status == .approved ? .rejected : .approved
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
                    Text(languageManager.localizedString(forKey: desc))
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
                        .fill(color)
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
    CustomRequestCard(status: .constant(.pending))
        .environmentObject(LanguageManager.shared)
}
