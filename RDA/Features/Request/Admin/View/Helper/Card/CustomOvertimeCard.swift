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
    var name: String = "Chetra"
    var startTime : String = "08:00 AM"
    var endTime : String = "12:00 PM"
    var date : String = "10 Dec, 2025"
    var member :  String = "5/10"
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
    
    private var statusShadowColor: Color {
        // Maps: pending=yellow, rejected=red, approved=blue
        switch status {
        case .pending: return .warning
        case .rejected: return .error
        case .approved: return .prime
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
    var overtimeID : String
    @ObservedObject var adminOvertimeViewModel: AdminOvertimeViewModel
    @StateObject private var alert = NativeAlertManager.shared
    var isApproved : Bool = false
    var body: some View {
        HStack(spacing: 20){
            Rectangle()
                .frame(width: 3.5, height: 100)
                .foregroundStyle(color)
                .cornerRadius(15)
            HStack(spacing: 30){
                VStack(alignment: .leading, spacing: 10){
                    
                    Text(languageManager.localizedString(forKey: "Stand By Instructor"))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption2).pointSize))
                        .foregroundStyle(colorScheme == .dark ? .white : .gray)
                    Text(languageManager.localizedString(forKey: name))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                        .foregroundStyle(.blac)
                        .bold()
                        .lineLimit(1)
                    Text(languageManager.localizedString(forKey: "Start from"))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption2).pointSize))
                        .foregroundStyle(colorScheme == .dark ? .white : .gray)
                    Text(languageManager.localizedString(forKey: startTime))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                        .foregroundStyle(.blac)
                        .bold()
                }
                VStack(alignment: .leading, spacing: 10){
                    
                    Text(languageManager.localizedString(forKey: "Date"))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption2).pointSize))
                        .foregroundStyle(colorScheme == .dark ? .white : .gray)
                    Text(languageManager.localizedString(forKey: date))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                        .foregroundStyle(.blac)
                        .bold()
                    Text(languageManager.localizedString(forKey: "End at"))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption2).pointSize))
                        .foregroundStyle(colorScheme == .dark ? .white : .gray)
                    Text(languageManager.localizedString(forKey: endTime))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                        .foregroundStyle(.blac)
                        .bold()
                }
                
                VStack(alignment: .leading, spacing: 10){
                    Text(languageManager.localizedString(forKey: "Member"))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption2).pointSize))
                        .foregroundStyle(colorScheme == .dark ? .white : .gray)
                    Text(languageManager.localizedString(forKey: member))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                        .foregroundStyle(.blac)
                        .bold()
                    Text(languageManager.localizedString(forKey: "Status"))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption2).pointSize))
                        .foregroundStyle(colorScheme == .dark ? .white : .gray)
                    
                    Button(action:{
                        if status == .pending {
                            showStatusPopup = true
                        }
                    }){
                        Text(languageManager.localizedString(forKey: status.rawValue))
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                            .foregroundStyle(color)
                            .bold()
                    }
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            ZStack(alignment: .leading){
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.whi)
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(
            color: Color.black.opacity(colorScheme == .dark ? 0.28 : 0.08),
            radius: 10,
            x: 0,
            y: 6
        )
        // Status "glow" shadow
        .shadow(
            color: statusShadowColor.opacity(colorScheme == .dark ? 0.18 : 0.10),
            radius: 12,
            x: 0,
            y: 0
        )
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
                        if isApproved {
                            if status == .approved {
                                let responseDialog = AdminPermissionRequest(responseDialog: "")
                                adminOvertimeViewModel.updateOvertimeStatus(overtimeID: overtimeID, status: .pending, responseDialog: responseDialog)
                            } else {
                                let responseDialog = AdminPermissionRequest(responseDialog: "")
                                adminOvertimeViewModel.updateOvertimeStatus(overtimeID: overtimeID, status: .approved, responseDialog: responseDialog)
                            }
                        } else {
                            if status == .approved {
                                let responseDialog = AdminPermissionRequest(responseDialog: "")
                                adminOvertimeViewModel.updateStaffOvertimeStatus(overtimeID: overtimeID, status: .pending, responseDialog: responseDialog)
                            } else {
                                let responseDialog = AdminPermissionRequest(responseDialog: "")
                                adminOvertimeViewModel.updateStaffOvertimeStatus(overtimeID: overtimeID, status: .approved, responseDialog: responseDialog)
                            }
                        }
                        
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
                    .disabled(status == .approved || status == .rejected)
                    
                    
                    // Reject Button
                    Button(action: {
                        showStatusPopup = false
                        
                       
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                            guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                                  let rootViewController = windowScene.windows.first?.rootViewController else {
                                return
                            }
                            
                            let alertController = UIAlertController(
                                title: languageManager.localizedString(forKey: "reject_overtime_request"),
                                message: languageManager.localizedString(forKey: "please_provide_reason_for_rejection"),
                                preferredStyle: .alert
                            )
                            
                            
                            alertController.addTextField { textField in
                                textField.placeholder = languageManager.localizedString(forKey: "enter_reason")
                                textField.autocapitalizationType = .sentences
                                textField.autocorrectionType = .yes
                            }
                            
                           
                            let confirmAction = UIAlertAction(
                                title: languageManager.localizedString(forKey: "Reject"),
                                style: .destructive
                            ) { _ in
                                guard let reasonText = alertController.textFields?.first?.text, !reasonText.isEmpty else {
                                    
                                    print("Reason cannot be empty")
                                    return
                                }
                                
                                
                                if isApproved {
                                    if status == .rejected {
                                        let responseDialog = AdminPermissionRequest(responseDialog: "")
                                        adminOvertimeViewModel.updateOvertimeStatus(overtimeID: overtimeID, status: .pending, responseDialog: responseDialog)
                                    } else {
                                        let responseDialog = AdminPermissionRequest(responseDialog: reasonText)
                                        adminOvertimeViewModel.updateOvertimeStatus(overtimeID: overtimeID, status: .rejected, responseDialog: responseDialog)
                                    }
                                } else {
                                    if status == .rejected {
                                        let responseDialog = AdminPermissionRequest(responseDialog: "")
                                        adminOvertimeViewModel.updateStaffOvertimeStatus(overtimeID: overtimeID, status: .pending, responseDialog: responseDialog)
                                    } else {
                                        let responseDialog = AdminPermissionRequest(responseDialog: reasonText)
                                        adminOvertimeViewModel.updateStaffOvertimeStatus(overtimeID: overtimeID, status: .rejected, responseDialog: responseDialog)
                                    }
                                }
                            }
                            
                            
                            let cancelAction = UIAlertAction(
                                title: languageManager.localizedString(forKey: "Cancel"),
                                style: .cancel
                            )
                            
                            alertController.addAction(cancelAction)
                            alertController.addAction(confirmAction)
                            
                            rootViewController.present(alertController, animated: true)
                        }
                    }) {
                        HStack {
                            Text(languageManager.localizedString(forKey: popupTitle[1].rawValue))
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .body).pointSize))
                            Spacer()
                        }
                        .foregroundStyle(.blac)
                        .padding()
                        .background(status == .rejected ? .warning.opacity(0.1) : .error.opacity(0.1))
                        .cornerRadius(10)
                    }
                    .disabled(status == .approved || status == .rejected)
                    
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


struct CustomOvertimeCardSkeleton: View {
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        HStack(spacing: 20) {
            Rectangle()
                .fill(Color.whi)
                .frame(width: 3.5, height: 100)
                .cornerRadius(15)
            
            HStack(spacing: 30) {
                VStack(alignment: .leading, spacing: 10) {
                    // "Stand By Instructor" label
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 80, height: 10)
                        .cornerRadius(5)
                    
                    // Name
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 60, height: 12)
                        .cornerRadius(6)
                    
                    // "Start from" label
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 50, height: 10)
                        .cornerRadius(5)
                    
                    // Start Time
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 50, height: 12)
                        .cornerRadius(6)
                }
                
                // Second Column - Date and End Time
                VStack(alignment: .leading, spacing: 10) {
                    // "Date" label
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 30, height: 10)
                        .cornerRadius(5)
                    
                    // Date
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 70, height: 12)
                        .cornerRadius(6)
                    
                    // "End at" label
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 35, height: 10)
                        .cornerRadius(5)
                    
                    // End Time
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 50, height: 12)
                        .cornerRadius(6)
                }
                
                // Third Column - Member and Status
                VStack(alignment: .leading, spacing: 10) {
                    // "Member" label
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 45, height: 10)
                        .cornerRadius(5)
                    
                    // Member count
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 30, height: 12)
                        .cornerRadius(6)
                    
                    // "Status" label
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 35, height: 10)
                        .cornerRadius(5)
                    
                    // Status button
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 60, height: 20)
                        .cornerRadius(10)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.whi.opacity(0.8))
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(radius: 0.2)
        .overlay {
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.gray.opacity(0.2), style: StrokeStyle(lineWidth: 1))
        }
        .redacted(reason: .placeholder)
        .shimmering() // Optional: Add shimmer effect
    }
}

#Preview {
//    CustomOvertimeCard(status: .constant(.approved), overtimeID: "", adminOvertimeViewModel: AdminOvertimeViewModel())
//        .environmentObject(LanguageManager.shared)
//        .preferredColorScheme(.dark)
    CustomOvertimeCardSkeleton()
        .environmentObject(LanguageManager.shared)
}
