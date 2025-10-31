//
//  Profile.swift
//  RDA
//
//  Created by sovanara  on 14/10/25.
//

import Foundation
import SwiftUI

struct HeaderComponentView: View {
    
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @Binding var userRoles: UserRoles
    var geometry: GeometryProxy
    
    
    @State var adminTitle = "welcom_back_admin"
    @State var studentName = "Moeurn Sovanara"
    @State var instructorName = "Penh Seyha"
    
    @State var adminSubtitle = "attendance_management_dashboard"
    @State var studentPosition = "class_pvh"
    @State var staffPosition = "it_instructor"
    
    var body: some View {
        HStack {
            HStack {
                Image(userRoles == .student ? "StudentProfile" :
                      userRoles == .staff ? "StaffProfile" : "HRDLogo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: geometry.size.width * 0.13,
                           height: geometry.size.width * 0.13)
                    .clipShape(RoundedRectangle(cornerRadius: userRoles == .admin ? 8 : geometry.size.width))
                
                VStack(alignment: .leading, spacing: 5) {
                    // Name
                    Text(userRoles == .student ? studentName :
                            userRoles == .staff ? instructorName : languageManager.localizedString(forKey: adminTitle))
                        .font(.custom(languageManager.getFont(),
                                      size: geometry.size.width * 0.04))
                        .fontWeight(.semibold)
                    
                    // Position
                    Text(userRoles == .student ? languageManager.localizedString(forKey: studentPosition) :
                            userRoles == .staff ? languageManager.localizedString(forKey: staffPosition) : languageManager.localizedString(forKey: adminSubtitle))
                        .font(.custom(languageManager.getFont(),
                                      size: geometry.size.width * 0.035))
                }
            }
            
            Spacer()
            
            NavigationLink(destination:{
                if userRoles == .student {
                    StudentNotificationView()
                } else if userRoles == .staff {
                    StaffNotificationView()
                } else {
                    AdminNotificationView()
                }
            }){
                Image(colorScheme == .dark ? "notification_white" : "notification")
                    .resizable()
                    .scaledToFit()
                    .frame(width: geometry.size.width * 0.07,
                           height: geometry.size.width * 0.07)
            }
        }
        .padding(.horizontal)
    }
}

enum UserRoles {
    case admin, student, staff
}

#Preview {
    GeometryReader { geometry in
        HeaderComponentView(userRoles: .constant(.student), geometry: geometry)
    }
    .environmentObject(LanguageManager.shared)
}
