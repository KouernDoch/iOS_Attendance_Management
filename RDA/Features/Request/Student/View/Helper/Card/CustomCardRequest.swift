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
    @State private var showStatusPopup = false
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
            VStack(alignment: .leading, spacing: 15){
                VStack(alignment: .leading, spacing: 15){
                    HStack(alignment: .top){
                        Text(languageManager.localizedString(forKey: title))
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                            .foregroundStyle(.blac)
                            .bold()
                        Spacer()
                        Button(action:{
//                            if(status == .pending) {
//                                showStatusPopup = true
//                            }
                        }){
                            Text(languageManager.localizedString(forKey: status.rawValue))
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                                .foregroundStyle(color)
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
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                        .foregroundStyle(colorScheme == .dark ? .white : .gray)
                        .lineLimit(1)
                }
                HStack{
                    HStack{
                        Image(systemName: "calendar")
                            .foregroundStyle(.secon)
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                            .fontWeight(.medium)
                        Text(languageManager.localizedString(forKey: date))
                            .foregroundStyle(colorScheme == .dark ? .white : .gray)
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                    }
                    HStack{
                        Image(systemName: "gauge.with.needle")
                            .foregroundStyle(.secon)
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                            .fontWeight(.medium)
                        Text(languageManager.localizedString(forKey: time))
                            .foregroundStyle(colorScheme == .dark ? .white : .gray)
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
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
                        .fill(Color(colorScheme == .dark ? .black : .white))
                    Rectangle()
                        .fill(color)
                        .frame(width: 14)
                        .clipShape(.rect(topLeadingRadius: 14, bottomLeadingRadius: 14))
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .shadow(radius: 1)
            .overlay{
                RoundedRectangle(cornerRadius: 15)
                    .stroke(Color(colorScheme == .dark ? color : .clear),style: StrokeStyle(lineWidth: 1))
            }
            
        }
        .padding(.vertical, 2)
        
        
    }
}

#Preview {
    CustomRequestCard(status: .constant(.pending))
        .environmentObject(LanguageManager.shared)
        .preferredColorScheme(.dark)
}
