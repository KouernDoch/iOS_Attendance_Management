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
    
    @StateObject var profile = ProfileAdminViewModel()
    
    var body: some View {
        HStack {
            HStack {
                if profile.isLoading{
                    HStack{
                        SkeletonView(shape: Circle())
                            .frame(width: geometry.size.width * 0.13)
                        VStack{
                            SkeletonView(shape: RoundedRectangle(cornerRadius: 12))
                                .frame(height: 15)
                                .padding(.trailing, 50)
                            SkeletonView(shape: RoundedRectangle(cornerRadius: 12))
                                .frame(height: 12)
                                .padding(.trailing, 120)
                        }
                    }
                }else if let profile = profile.user{
                    KFImageView(imageUrl: profile.userInfo?.imageURL ?? "", size: geometry.size.width * 0.13)
                    VStack(alignment: .leading, spacing: 5) {
                        // Name
                        Text(userRoles == .student ? (profile.fullName ?? "") :
                                userRoles == .staff ? (profile.fullName ?? "") : languageManager.localizedString(forKey: adminTitle))
                        .font(.custom(languageManager.getFont(),
                                      size: geometry.size.width * 0.04))
                        .fontWeight(.semibold)
                        
                        // Position
                        Text(userRoles == .student ? languageManager.localizedString(forKey: studentPosition) :
                                userRoles == .staff ? languageManager.localizedString(forKey: staffPosition) : languageManager.localizedString(forKey: adminSubtitle))
                        .font(.custom(languageManager.getFont(),
                                      size: geometry.size.width * 0.035))
                    }
                }else{
                    if let error = profile.errorMessage{
                        Text("\(error)")
                    }
                }
            }
            .task {
                await profile.loadAdminProfile()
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
