import Foundation
import SwiftUI

struct HeaderComponentView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    
    @Binding var userRoles: UserRoles
    var geometry: GeometryProxy
    
    @State var adminTitle = "welcom_back_admin"
    @State var adminSubtitle = "attendance_management_dashboard"
    @EnvironmentObject var profileViewModel: ProfileAdminViewModel
    @State var showProfile: Bool = false
    
    @State var hasLoad = false
    
    @StateObject var studentNotification = StudentNotificationViewModel()
    @StateObject var staffNotification = StaffNotificationViewModel()
    @StateObject var adminNotification = AdminNotificationViewModel()
    var body: some View {
        HStack {
            HStack {
                if profileViewModel.isLoading{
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
                }else if let profile = profileViewModel.user{
                    KFImageView(imageUrl: profile.userInfo?.imageURL ?? "", size: geometry.size.width * 0.13)
                        .onTapGesture {
                            showProfile = true
                        }
                    VStack(alignment: .leading, spacing: 5) {
                        // Name
                        Text(userRoles == .student ? (profile.fullName ?? "") :
                                userRoles == .staff ? (profile.fullName ?? "") : languageManager.localizedString(forKey: adminTitle))
                        .font(.custom(languageManager.getFont(),
                                      size: geometry.size.width * 0.04))
                        .fontWeight(.semibold)
                        if userRoles == .admin{
                            Text(languageManager.localizedString(forKey: adminSubtitle))
                                .font(.custom(languageManager.getFont(),
                                              size: geometry.size.width * 0.035))
                        }else if userRoles == .staff{
                            Text(languageManager.localizedString(forKey: "it_instructor"))
                                .font(.custom(languageManager.getFont(),
                                              size: geometry.size.width * 0.035))
                        }else{
                            Text(profile.userInfo?.role?.capitalized ?? "Unkown")
                                .font(.custom(languageManager.getFont(),
                                              size: geometry.size.width * 0.035))
                        }
                    }
                }else{
                    if let error = profileViewModel.errorMessage{
                        Text("\(error)")
                    }
                }
            }
            .navigationDestination(isPresented: $showProfile, destination: {
                Group{
                    if userRoles == . admin {
                        ProfileAdminView()
                            .environmentObject(profileViewModel)
                    }else if userRoles == .staff{
                        ProfileStaffView()
                            .environmentObject(profileViewModel)
                    }else{
                        ProfileStudentView()
                            .environmentObject(profileViewModel)
                    }
                }
            })
            .onAppear{
                Task{
                    if  !profileViewModel.hasLoad{
                        await profileViewModel.loadAdminProfile()
                        profileViewModel.hasLoad = true
                    }
                    // Always refresh notifications to get latest badge count
                    if userRoles == .student {
                        await studentNotification.fetchAll()
                    } else if userRoles == .staff {
                        await staffNotification.fetchAll()
                    } else if userRoles == .admin {
                        await adminNotification.fetchAll()
                    }
                }
            }
            Spacer()
            
            NavigationLink(destination: {
                if userRoles == .student {
                    StudentNotificationView()
                        .onDisappear {
                            // Refresh notifications when returning from notification screen
                            Task {
                                await studentNotification.fetchAll()
                            }
                        }
                } else if userRoles == .staff {
                    StaffNotificationView()
                        .onDisappear {
                            // Refresh notifications when returning from notification screen
                            Task {
                                await staffNotification.fetchAll()
                            }
                        }
                } else {
                    AdminNotificationView()
                        .onDisappear {
                            // Refresh notifications when returning from notification screen
                            Task {
                                await adminNotification.fetchAll()
                            }
                        }
                }
            }) {
                Image(colorScheme == .dark ? "notification_white" : "notification")
                    .resizable()
                    .scaledToFit()
                    .frame(width: geometry.size.width * 0.07,
                           height: geometry.size.width * 0.07)
                    .overlay(alignment: .topTrailing) {
                        if (userRoles == .student && studentNotification.totalBadgeCount > 0) ||
                           (userRoles == .staff && staffNotification.totalBadgeCount > 0) ||
                           (userRoles == .admin && adminNotification.totalBadgeCount > 0) {
                            Circle()
                                .fill(Color.red)
                                .frame(width: 7, height: 7)
                        }
                    }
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
