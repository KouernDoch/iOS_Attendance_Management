import Foundation
import SwiftUI

struct HeaderComponentView: View {
    @StateObject private var networkMonitor = NetworkMonitor.shared
    @State private var showNoInternetSheet = false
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
                    if !networkMonitor.isConnected {
                        showNoInternetSheet = true
                        return
                    }
                    if  !profileViewModel.hasLoad{
                        await profileViewModel.loadAdminProfile()
                        profileViewModel.hasLoad = true
                    }
                }
            }
            .sheet(isPresented: $showNoInternetSheet) {
                NoInternetSheetView(
                    networkMonitor: networkMonitor,
                    isPresented: $showNoInternetSheet
                )
            }
            
            Spacer()
            
            ZStack(alignment: .topTrailing) {
                NavigationLink(destination: {
                    if userRoles == .student {
                        StudentNotificationView()
                    } else if userRoles == .staff {
                        StaffNotificationView()
                    } else {
                        AdminNotificationView()
                    }
                }) {
                    Image(colorScheme == .dark ? "notification_white" : "notification")
                        .resizable()
                        .scaledToFit()
                        .frame(width: geometry.size.width * 0.07,
                               height: geometry.size.width * 0.07)
                }
                if userRoles == .student  && studentNotification.initialUnreadAll > 0{
                    BadgeTopHeaderNotification(value: studentNotification.initialUnreadAll)
                }else if userRoles == .staff && staffNotification.initialUnreadAll > 0{
                    BadgeTopHeaderNotification(value: staffNotification.initialUnreadAll)
                }else{
                    if adminNotification.initialUnreadAll > 0{
                        BadgeTopHeaderNotification(value: adminNotification.initialUnreadAll)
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
struct BadgeTopHeaderNotification: View {
    @State var value: Int
    var body: some View {
        Text("\(value > 9 ? "9+" : "\(value)")")
            .font(.system(size: 10, weight: .bold))
            .foregroundColor(.white)
            .padding(value > 9 ? 4 : 5)
            .background(Color.red)
            .clipShape(Circle())
            .offset(x: 8, y: -4)
    }
}
