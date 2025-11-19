//
//  CustomAdminRequestCard.swift
//  RDA
//
//  Created by Eang Kimlong on 10/20/25.
//

import SwiftUI
import Kingfisher

protocol AllowedAdminViewModel: ObservableObject {
    func updateStatus(permissionId: String, statusType: Status, responseDialog: AdminPermissionRequest)
}


struct CustomAdminRequestCard<T: AllowedAdminViewModel>: View {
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
    var popupTitle : [Status] {
        switch status {
        case .approved:
            return [.pending, .rejected]
        case .rejected:
            return [.approved, .pending]
        case .pending:
            return [.approved, .rejected]
        }
    }
    var durationText: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMMM yyyy"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        
        guard let start = formatter.date(from: date),
              let end = formatter.date(from: time) else {
            return "Invalid"
        }
        
        let calendar = Calendar.current
        let diff = calendar.dateComponents([.day, .hour], from: start, to: end)
        
        if let days = diff.day, days > 0 {
            return "\(days) day\(days == 1 ? "" : "s")"
        } else if let hours = diff.hour, hours > 0 {
            return "\(hours) hour\(hours == 1 ? "" : "s")"
        } else {
            return "2 Hours"
        }
    }
    
    var leaveID : String = ""
    var permissionID : String = ""
    @ObservedObject var adminPermissionViewModel: T
    @Binding var isChangeStatus: Bool
    var body: some View {
        HStack(spacing: 15){
            VStack(spacing: 10){
//                Image(imageProfile)
//                    .resizable()
//                    .frame(width: 60, height: 60)
//                    .clipShape(.capsule)
                KFImageView(imageUrl: imageProfile, size: 60)
                    .clipShape(Capsule())
                Text(languageManager.localizedString(forKey: name))
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption2).pointSize))
                    .foregroundStyle(.blac)
            }
            .frame(width: 70)
            Rectangle()
                .frame(width: 4, height: 110)
                .foregroundStyle(color)
                .cornerRadius(15)
            VStack(alignment: .leading, spacing: 20){
                VStack(alignment: .leading, spacing: 15){
                    HStack(alignment: .top){
                        Text(languageManager.localizedString(forKey: title))
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                            .foregroundStyle(.blac)
                            .bold()
                        Spacer()
                        Button(action:{
                            showStatusPopup = true
                        }){
                            Text(languageManager.localizedString(forKey: status.rawValue))
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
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
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                        .foregroundStyle(colorScheme == .dark ? .white : .gray)
                        .lineLimit(1)
                }
                HStack{
                    HStack{
                        Image(systemName: "calendar")
                            .foregroundStyle(.secon)
                        Text(languageManager.localizedString(forKey: date.formattedDate()))
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                            .foregroundStyle(colorScheme == .dark ? .white : .gray)
                    }
                    HStack{
                        Image(systemName: "gauge.with.needle")
                            .foregroundStyle(.secon)
                        Text(languageManager.localizedString(forKey: leaveID == "" ? time : durationText))
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                            .foregroundStyle(colorScheme == .dark ? .white : .gray)
                    }
                    Spacer()
                    Text(languageManager.localizedString(forKey: role))
                        .foregroundStyle(colorScheme == .dark ? .white : .gray)
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                        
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
                    .fill(Color.whi)
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(radius: 0.2)
        .overlay{
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color(colorScheme == .dark ? color : .clear),style: StrokeStyle(lineWidth: 1))
        }
        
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
                        if leaveID == "" {
                            if status == .approved {
                                let responseDialog = AdminPermissionRequest(responseDialog: "")
                                adminPermissionViewModel.updateStatus(permissionId: permissionID, statusType: .pending, responseDialog: responseDialog)
                                status = .pending
                            } else {
                                let responseDialog = AdminPermissionRequest(responseDialog: "")
                                adminPermissionViewModel.updateStatus(permissionId: permissionID, statusType: .approved, responseDialog: responseDialog)
                                status = .approved
                            }
                        }
                        if permissionID == "" {
                            if status == .approved {
                                let responseDialog = AdminPermissionRequest(responseDialog: "")
                                adminPermissionViewModel.updateStatus(permissionId: leaveID, statusType: .pending, responseDialog: responseDialog)
                                status = .pending
                            } else {
                                let responseDialog = AdminPermissionRequest(responseDialog: "")
                                adminPermissionViewModel.updateStatus(permissionId: leaveID, statusType: .approved, responseDialog: responseDialog)
                                status = .approved
                            }
                        }
                        isChangeStatus = true
                        showStatusPopup = false
                    }) {
                        HStack {
//                            Text("✅")
                            Text(languageManager.localizedString(forKey: popupTitle[0].rawValue))
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .body).pointSize))
                            Spacer()
                        }
                        .foregroundStyle(.blac)
                        .padding()
                        .background(status == .approved ? .warning.opacity(0.1) : .prime.opacity(0.1))
                        .cornerRadius(10)
                    }
                    
                    // Reject Button
                    Button(action: {
                        if leaveID == "" {
                            if status == .rejected {
                                let responseDialog = AdminPermissionRequest(responseDialog: "")
                                adminPermissionViewModel.updateStatus(permissionId: permissionID, statusType: .pending, responseDialog: responseDialog)
                                status = .pending
                            } else {
                                let responseDialog = AdminPermissionRequest(responseDialog: "Yes Yes")
                                adminPermissionViewModel.updateStatus(permissionId: permissionID, statusType: .rejected, responseDialog: responseDialog)
                                status = .rejected
                            }
                        }
                        if permissionID == "" {
                            if status == .rejected {
                                let responseDialog = AdminPermissionRequest(responseDialog: "")
                                adminPermissionViewModel.updateStatus(permissionId: leaveID, statusType: .pending, responseDialog: responseDialog)
                                status = .pending
                            } else {
                                let responseDialog = AdminPermissionRequest(responseDialog: "Yes Yes")
                                adminPermissionViewModel.updateStatus(permissionId: leaveID, statusType: .rejected, responseDialog: responseDialog)
                                status = .rejected
                            }
                        }
                        showStatusPopup = false
                    }) {
                        HStack {
//                            Text("❌")
                            Text(languageManager.localizedString(forKey: popupTitle[1].rawValue))
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .body).pointSize))
                            Spacer()
                        }
                        .foregroundStyle(.blac)
                        .padding()
                        .background(status == .rejected ? .warning.opacity(0.1) : .error.opacity(0.1))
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

//#Preview {
//    CustomAdminRequestCard(status: .constant(.rejected), leaveID: "", mockDataViewModel: MockDataViewModel(), isChangeStatus: .constant(false))
//        .padding()
//        .environmentObject(LanguageManager.shared)
//}
