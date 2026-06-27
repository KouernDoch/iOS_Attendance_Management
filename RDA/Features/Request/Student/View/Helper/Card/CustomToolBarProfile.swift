//
//  CustomToolBarProfile.swift
//  RDA
//
//  Created by Eang Kimlong on 10/16/25.
//

import Foundation
import SwiftUI

struct CustomToolBarProfile: View {
    
    @EnvironmentObject var languageManager: LanguageManager
    var geometry: GeometryProxy
    
    var fullname = "Moeurn Sovanara"
    var studentClass = "PVH"
    
    var status : Status = .approved
    var imageUrl : String = "student3"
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
        
        HStack {
            HStack {
                KFImageView(imageUrl: imageUrl, size: geometry.size.width * 0.13, cornerRadius: geometry.size.width)
//                Image(imageUrl)
//                    .resizable()
//                    .scaledToFit()
//                    .frame(width: geometry.size.width * 0.13,
//                           height: geometry.size.width * 0.13)
//                    .clipShape(RoundedRectangle(cornerRadius: geometry.size.width))
                
                VStack(alignment: .leading, spacing: 5) {
                    // Name
                    Text(fullname)
                    .font(.custom(languageManager.getFont(), size: 18))
                        .fontWeight(.semibold)
                    
                    // Position
                    Text(studentClass)
                        .font(.custom(languageManager.getFont(),
                                      size: geometry.size.width * 0.035))
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            Button(action:{
                
            }){
                Text(languageManager.localizedString(forKey: status.rawValue))
                    .foregroundStyle(color)
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption1).pointSize))
                    .fontWeight(.medium)
                    .padding(.horizontal,16)
                    .padding(.vertical,6)
                    .padding(.horizontal,3)
                    .overlay {
                        ZStack {
                            RoundedRectangle(cornerRadius: 7)
                                .fill(color.opacity(0.1))
                            RoundedRectangle(cornerRadius: 7)
                                .strokeBorder(color, lineWidth: 1)
                        }
                    }
            }
        }
        //.padding(.horizontal)
    }
}


//#Preview {
//    GeometryReader { geometry in
//        CustomToolBarProfile(geometry: geometry)
//    }
//    .environmentObject(LanguageManager.shared)
//}
