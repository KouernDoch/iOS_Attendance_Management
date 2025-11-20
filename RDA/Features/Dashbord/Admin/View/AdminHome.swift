import SwiftUI
import Foundation

struct HomeView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @State var role: UserRoles = .admin
    @Binding var isUnlocked: Bool
    
    @State var isSelected: Bool = false
    
    @StateObject var adminStatisticViewModel = AdminStatisticViewModel()
    @StateObject var todayRequestPerViewModel = TodayRequestPerViewModel()
    @StateObject var adminPermissionViewModel: AdminPermissionViewModel = AdminPermissionViewModel()
    
//    let filterOptions: [String] = ["PVH", "KPS", "BTB", "PP", "SR"]
    @State var selectedFilters: Set<String> = []
    
    var body: some View {
        GeometryReader{ geo in
            NavigationStack {
                HeaderComponentView(userRoles: $role, geometry: geo)
                ScrollView{
                    ZStack {
                        Color(colorScheme == .light ? Color.background : Color.clear)
                            .ignoresSafeArea(.all)
                        
// ------------------------- MARK: - Today Student Attendance -------------------------
                        VStack(alignment: .leading, spacing: 16){
                            HStack{
                                Text(LanguageManager.shared.localizedString(forKey: "today_students_attendance"))
                                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                Spacer()
                                
                                Menu(content: {
                                    ForEach(adminStatisticViewModel.classes, id: \.self) { classs in
                                        Button(action: {
                                            if selectedFilters.contains(classs) {
                                                selectedFilters.remove(classs)
                                            }else{
                                                selectedFilters.insert(classs)
                                            }
                                        }, label: {
                                            Image(systemName: selectedFilters.contains(classs) ? "checkmark.square.fill" : "square")
                                            Text(classs)
                                        })
                                    }
                                }, label: {
                                    Image(systemName: "slider.horizontal.3")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: geo.size.width * 0.05)
                                        .foregroundColor(.blac)
                                })
                            }
                            .padding(.top)
                            
                            AdminMultiGaugeView(geo: geo)
                            
// ------------------------- MARK: - Today Staff Attendance -------------------------
                            VStack (alignment: .leading){
                                Text(languageManager.localizedString(forKey: "today_staff_attendance"))
                                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                    .padding(.leading)
                                Grid (alignment: .topLeading, horizontalSpacing: 16){
                                    GridRow{
                                        StaffAttendanceView(geo: geo)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 10)
                                                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                            )
                                        
                                        Grid (alignment: .topLeading, verticalSpacing: 16){
                                            GridRow{
//                                                StaffLateView(geo: geo)
                                                
                                                StaffProgressBarView(
                                                    title: languageManager.localizedString(forKey: "late"),
                                                    maxCount: adminStatisticViewModel.adminStatisticModelAdminStats?.totalStaff ?? 0,
                                                    progressColor: Color(red: 1.0, green: 0.66, blue: 0.38),
                                                    count: adminStatisticViewModel.adminStatisticModelAdminStats?.staffLate ?? 0,
                                                    geo: geo)
                                                    .overlay(
                                                        RoundedRectangle(cornerRadius: 10)
                                                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                                    )
                                            }
                                            
                                            GridRow{
                                                StaffProgressBarView(
                                                    title: languageManager.localizedString(forKey: "absent"),
                                                    maxCount: adminStatisticViewModel.adminStatisticModelAdminStats?.totalStaff ?? 0,
                                                    progressColor: Color(red: 249/255, green: 99/255, blue: 99/255),
                                                    count: adminStatisticViewModel.adminStatisticModelAdminStats?.staffAbsent ?? 0,
                                                    geo: geo)
                                                    .overlay(
                                                        RoundedRectangle(cornerRadius: 10)
                                                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                                    )
                                            }
                                        }
                                        .task {
                                            await adminStatisticViewModel.fetchAdminStatistic()
                                        }
                                    }
                                }
                            }
                            
// ------------------------- MARK: - Today Request Permision -------------------------
                            VStack (alignment: .leading){
                                Text(languageManager.localizedString(forKey: "today_request_permission"))
                                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                VStack (spacing: 15){
                                    ForEach(todayRequestPerViewModel.todayRequestPerModelItem, id: \.permissionId){ permission in
                                        VStack{                                            
                                            NavigationLink(
                                                destination: PermissionDetailView(
                                                    role: .admin,
                                                    permissionId: permission.permissionId,
                                                    adminPermissionViewModel: adminPermissionViewModel
                                                )
                                            ) {
                                                RequestPermissionCardView(
                                                    geo: geo,
                                                    role: .admin,
                                                    permission: permission
                                                )
//                                    ExtraActivityCardView(geo: geo, id: "",overViewModel: overViewModel)
                                            }
                                        }
                                    }
                                }
                                .padding(.bottom)
                                .task {
                                    await todayRequestPerViewModel.fetchTodayRequestPermission(page: 1, size: 10)
                                }
                                
                            }
                            .padding(.bottom)
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .scrollIndicators(.hidden)
        }
    }
    
}

#Preview {
//    HomeView(isUnlocked: .constant(true))
    ContentView()
        .environmentObject(LanguageManager.shared)
}
