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
    @Binding var status: Status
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
                .frame(width: 3.5, height: 100)
                .foregroundStyle(color)
                .cornerRadius(15)
            VStack(alignment: .leading, spacing: 15){
                VStack(alignment: .leading, spacing: 10){
                    HStack(alignment: .top){
                        Text(languageManager.localizedString(forKey: title))
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                            .foregroundStyle(.blac)
                            .bold()
                        Spacer()
                        Button(action:{
                            if(status == .pending){
                                showStatusPopup = true
                            }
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
        
        .popover(isPresented: $showStatusPopup, attachmentAnchor: .point(.bottom)) {
            VStack(alignment: .leading,spacing: 15) {
                Text("Select Status")
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .title3).pointSize))
                    .bold()
                    .padding(.top, 10)
                    .padding(.horizontal)
                
                Divider()
                
                VStack(spacing: 12) {
                    // Approve Button
                    Button(action: {
                        status = .approved
                        showStatusPopup = false
                    }) {
                        HStack {
                            Text("✅")
                            Text(languageManager.localizedString(forKey: Status.approved.rawValue))
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .body).pointSize))
                            Spacer()
                        }
                        .foregroundStyle(.blac)
                        .padding()
                        .background(Color.prime.opacity(0.1))
                        .cornerRadius(10)
                    }
                    
                    // Reject Button
                    Button(action: {
                        status = .rejected
                        showStatusPopup = false
                    }) {
                        HStack {
                            Text("❌")
                            Text(languageManager.localizedString(forKey: Status.rejected.rawValue))
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .body).pointSize))
                            Spacer()
                        }
                        .foregroundStyle(.blac)
                        .padding()
                        .background(Color.error.opacity(0.1))
                        .cornerRadius(10)
                    }
                    
                    // Cancel Button
                    Button(action: {
                        showStatusPopup = false
                    }) {
                        Text("Cancel")
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .body).pointSize))
                            .foregroundStyle(.gra)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(10)
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 10)
            }
            .frame(minWidth: 300)
            .presentationCompactAdaptation(.popover)
        }
        
    }
}

#Preview {
//    CustomAdminRequestCard()
//        .padding()
//        .environmentObject(LanguageManager.shared)
//        //.background(.red)
}
