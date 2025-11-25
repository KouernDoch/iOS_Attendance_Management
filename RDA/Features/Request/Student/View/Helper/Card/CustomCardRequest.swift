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
    var isLoadingContent: Bool = false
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
    
    private var formattedTime: String {
        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "HH:mm:ss"
        timeFormatter.locale = Locale(identifier: "en_US_POSIX")
        
        if let date = timeFormatter.date(from: time) {
            let outputFormatter = DateFormatter()
            outputFormatter.dateFormat = "HH:mm"
            return outputFormatter.string(from: date)
        }
        
        return time
    }
    private func formattedDate(from date: String) -> String {
        let possibleFormats = [
            "yyyy-MM-dd",   // e.g. "2020-11-20"
            "dd MMMM yyyy", // e.g. "10 November 2025"
            "dd MMM yyyy"   // optional: "10 Nov 2025"
        ]
        
        let outputFormatter = DateFormatter()
        outputFormatter.dateFormat = "dd MMM yyyy" // → "10 Nov 2025"
        outputFormatter.locale = Locale(identifier: "en_US_POSIX")
        
        for format in possibleFormats {
            let inputFormatter = DateFormatter()
            inputFormatter.dateFormat = format
            inputFormatter.locale = Locale(identifier: "en_US_POSIX")
            
            if let dateObject = inputFormatter.date(from: date) {
                return outputFormatter.string(from: dateObject)
            }
        }
        
        // fallback if none match
        return date
    }


    var iconUrl: String = "gauge.with.needle"
    var body: some View {
        HStack(spacing: 0){
            VStack(alignment: .leading, spacing: 15){
                VStack(alignment: .leading, spacing: 15){
                    if isLoadingContent {
                        SkeletonView(shape: RoundedRectangle(cornerRadius: 6))
                            .frame(height: 18)
                        
                        SkeletonView(shape: RoundedRectangle(cornerRadius: 10))
                            .frame(width: 90, height: 24)
                            .padding(.top, 4)
                    } else {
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
                    }
                    
                    if isLoadingContent {
                            SkeletonView(shape: RoundedRectangle(cornerRadius: 6))
                                .frame(height: 14)
                                .padding(.top, 10)
                    } else {
                        Text(languageManager.localizedString(forKey: desc))
                            .font(.custom(languageManager.getFont(),
                                          size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                            .foregroundStyle(colorScheme == .dark ? .white : .gray)
                            .lineLimit(1)
                    }
                }
                
                if isLoadingContent {
                        HStack(spacing: 12) {
                            SkeletonView(shape: RoundedRectangle(cornerRadius: 6))
                                .frame(width: 100, height: 12)

                            SkeletonView(shape: RoundedRectangle(cornerRadius: 6))
                                .frame(width: 80, height: 12)
                        }
                        .padding(.top, 5)
                } else {
                    HStack{
                        HStack{
                            Image(systemName: "calendar")
                                .foregroundStyle(.secon)
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                                .fontWeight(.medium)
                            Text(languageManager.localizedString(forKey: formattedDate(from: date)))
                                .foregroundStyle(colorScheme == .dark ? .white : .gray)
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                        }
                        HStack{
                            Image(systemName: iconUrl)
                                .foregroundStyle(.secon)
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                                .fontWeight(.medium)
                            Text(languageManager.localizedString(forKey: (iconUrl == "calendar") ? formattedDate(from: time): formattedTime))
                                .foregroundStyle(colorScheme == .dark ? .white : .gray)
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                        }
                    }
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption2).pointSize))
                }

            }
            .padding()
            .padding(.leading, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                ZStack(alignment: .leading){
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color(colorScheme == .dark ? .black : .white))
                    if isLoadingContent {
                        SkeletonView(shape: RoundedRectangle(cornerRadius: 6))
                            .frame(width: 14)
                            .clipShape(.rect(topLeadingRadius: 14, bottomLeadingRadius: 14))
                    }else {
                        Rectangle()
                            .fill(color)
                            .frame(width: 14)
                            .clipShape(.rect(topLeadingRadius: 14, bottomLeadingRadius: 14))
                    }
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

struct CustomRequestCardSkeleton: View {
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 15) {

                // Title + Status Skeleton
                VStack(alignment: .leading, spacing: 15) {

                    HStack {
                        SkeletonView(shape: RoundedRectangle(cornerRadius: 6))
                            .frame(width: 160, height: 18) // title

                        Spacer()

                        SkeletonView(shape: RoundedRectangle(cornerRadius: 10))
                            .frame(width: 80, height: 24) // status pill
                    }

                    SkeletonView(shape: RoundedRectangle(cornerRadius: 6))
                        .frame(height: 12) // subtitle line
                        .padding(.top, 4)
                }

                // Date + Time Skeleton Row
                HStack(spacing: 12) {
                    SkeletonView(shape: RoundedRectangle(cornerRadius: 6))
                        .frame(width: 120, height: 14)

                    SkeletonView(shape: RoundedRectangle(cornerRadius: 6))
                        .frame(width: 120, height: 14)
                }
                .padding(.top, 5)

            }
            .padding()
            .padding(.leading, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color(colorScheme == .dark ? .black : .white))

                    SkeletonView(shape: RoundedRectangle(cornerRadius: 6))
                        .frame(width: 14)
                        .clipShape(.rect(topLeadingRadius: 14,
                                         bottomLeadingRadius: 14))
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .shadow(radius: 1)
        }
        .padding(.vertical, 2)
    }
}

#Preview {
//    CustomRequestCard(status: .constant(.pending))
    CustomRequestCardSkeleton()
        .environmentObject(LanguageManager.shared)
        
}
