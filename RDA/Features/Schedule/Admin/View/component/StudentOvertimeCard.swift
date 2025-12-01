//
//  StudentOvertimeCard.swift
//  RDA
//
//  Created by sovanara  on 25/11/25.
//
import SwiftUI

struct StudentOvertimeCard: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    let student: StudentsWithOT
    
    var status: Status {
        switch student.status.uppercased() {
        case "APPROVED":
            return .approved
        case "REJECTED":
            return .rejected
        default:
            return .pending
        }
    }
    
    var statusColor: Color {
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
        ZStack(alignment: .topTrailing) {
            HStack(spacing: 15) {
                if let imageURL = student.currentUser.userInfo.imageURL, !imageURL.isEmpty {
                    KFImageView(imageUrl: imageURL, size: 60)
                } else {
                    Image(systemName: "person.circle.fill")
                        .resizable()
                        .frame(width: 60, height: 60)
                        .foregroundStyle(.gray)
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text(student.currentUser.fullName)
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                        .fontWeight(.semibold)
                        .foregroundStyle(colorScheme == .dark ? .white : .black)
                    
                    Text(student.currentUser.email)
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                        .foregroundStyle(colorScheme == .dark ? .gray : .secondary)
                    
                    HStack(spacing: 5) {
                        Text("\(student.startedTime) - \(student.endedTime)")
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                            .foregroundStyle(colorScheme == .dark ? .white : .black)
                    }
                    
                    if !student.objective.isEmpty {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Objective:")
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                                .foregroundStyle(colorScheme == .dark ? .gray : .secondary)
                            Text(student.objective)
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                                .foregroundStyle(colorScheme == .dark ? .white : .black)
                                .lineLimit(2)
                        }
                    }
                    
                    HStack {
                        Spacer()
                        Text("\(languageManager.localizedString(forKey: "duration")): \(student.duration.formattedOnlyHourly())")
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                            .foregroundStyle(colorScheme == .dark ? .gray : .secondary)
                    }
                }
                
                Spacer()
            }
            
            Text(status.rawValue)
                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption2).pointSize))
                .fontWeight(.bold)
                .foregroundStyle(statusColor)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(statusColor.opacity(0.2))
                )
        }
    }
}
