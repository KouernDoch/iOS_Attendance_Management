//
//  InstructorCard.swift
//  RDA
//
//  Created by sovanara  on 25/11/25.
//

import SwiftUI

struct InstructorCard: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    let instructor: StandByInstructor
    
    var body: some View {
        HStack(spacing: 15) {
            if let imageURL = instructor.userInfo.imageURL, !imageURL.isEmpty {
                KFImageView(imageUrl: imageURL, size: 60)
            } else {
                Image(systemName: "person.circle.fill")
                    .resizable()
                    .frame(width: 60, height: 60)
                    .foregroundStyle(.gray)
            }
            
            VStack(alignment: .leading, spacing: 5) {
                Text(instructor.fullName)
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                    .fontWeight(.semibold)
                    .foregroundStyle(colorScheme == .dark ? .white : .black)
                
                Text(instructor.email)
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                    .foregroundStyle(colorScheme == .dark ? .gray : .secondary)
                
//                if let university = instructor.userInfo.university {
//                    Text(university)
//                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
//                        .foregroundStyle(colorScheme == .dark ? .gray : .secondary)
//                }
            }
            
            Spacer()
        }
    }
}
