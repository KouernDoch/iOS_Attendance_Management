//
//  Profile.swift
//  RDA
//
//  Created by sovanara  on 14/10/25.
//

import Foundation
import SwiftUI

struct ProfileComponentView: View {
    
    @EnvironmentObject var languageManager: LanguageManager
    @Binding var userRoles: UserRoles
    var geometry: GeometryProxy
    
    
    @State var adminTitle = "Welcom Back, Admin!!"
    @State var studentName = "Moeurn Sovanara"
    @State var instructorName = "Penh Seyha"
    
    @State var adminSubtitle = "Attendance management dashboard"
    @State var studentPosition = "Class PVH"
    @State var staffPosition = "IT Instructor"
    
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
                         userRoles == .staff ? instructorName : adminTitle)
                        .font(.custom(languageManager.getFont(),
                                      size: geometry.size.width * 0.04))
                        .fontWeight(.semibold)
                    
                    // Position
                    Text(userRoles == .student ? studentPosition :
                         userRoles == .staff ? staffPosition : adminSubtitle)
                        .font(.custom(languageManager.getFont(),
                                      size: geometry.size.width * 0.035))
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            Button(action: {
                
                
                
                
                // Notification action
                
                
                
            }) {
                Image("notification")
                    .resizable()
                    .scaledToFit()
                    .frame(width: geometry.size.width * 0.08,
                           height: geometry.size.width * 0.08)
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
        ProfileComponentView(userRoles: .constant(.admin), geometry: geometry)
    }
    .environmentObject(LanguageManager.shared)
}
