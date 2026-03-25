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
    @StateObject var getAllClassViewModel = GetAllClassViewModel()
    
//    let filterOptions: [String] = ["PVH", "KPS", "BTB", "PP", "SR"]
    @State private var selectedFilters: Set<String> = []
    @State private var showSkeleton = false
    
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
                            // ------------------------- MARK: - Today Student Attendance (Card) -------------------------
                            VStack(alignment: .leading, spacing: 16) {
                                HStack{
                                    Text(LanguageManager.shared.localizedString(forKey: "today_students_attendance"))
                                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                        .fontWeight(.semibold)
                                    Spacer()
                                    
                                    Menu(content: {
                                        ForEach(getAllClassViewModel.getAllClassModelPayload ?? [] , id: \.classID){ classs in
                                            Button(action: {
                                                if selectedFilters.contains(classs.className) {
                                                    selectedFilters.remove(classs.className)
                                                    adminStatisticViewModel.selectedClass = nil
                                                }else{
                                                    selectedFilters.removeAll()
                                                    selectedFilters.insert(classs.className)
                                                    adminStatisticViewModel.selectedClass = classs.classID
                                                }
                                                
                                                print("Classs Name : \(classs.className)")
                                                print("Classs ID : \(classs.classID)")
                                                print("View Model.Selected Class : \(adminStatisticViewModel.selectedClass ?? "None")")
                                                
                                            }, label: {
                                                Image(systemName: selectedFilters.contains(classs.className) ? "checkmark.square.fill" : "square")
                                                Text(classs.className)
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
                                .onChange(of: adminStatisticViewModel.selectedClass) { newValue, _  in
                                    Task{
                                        print("Selected class changed: \(newValue ?? "None")")
                                        await adminStatisticViewModel.fetchAdminStatistic()
                                    }
                                }
                                .task {
                                    await getAllClassViewModel.fetchGetAllClass()
                                    await adminStatisticViewModel.fetchAdminStatistic()
                                }
                                
                                AdminMultiGaugeView(
                                    adminStatisticViewModel: adminStatisticViewModel,
                                    geo: geo
                                )
                            }
                            .padding(14)
                            .background(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .fill(colorScheme == .light ? Color.whi : Color(uiColor: .secondarySystemGroupedBackground))
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .stroke(Color.gray.opacity(colorScheme == .dark ? 0.15 : 0.08), lineWidth: 1)
                            )
                            .shadow(
                                color: Color.black.opacity(colorScheme == .dark ? 0.35 : 0.08),
                                radius: 16,
                                x: 0,
                                y: 8
                            )
                            
// ------------------------- MARK: - Today Staff Attendance -------------------------
                            // ------------------------- MARK: - Today Staff Attendance (Card) -------------------------
                            VStack (alignment: .leading){
                                Text(languageManager.localizedString(forKey: "today_staff_attendance"))
                                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                    .fontWeight(.semibold)
                                Grid (alignment: .topLeading, horizontalSpacing: 16){
                                    GridRow{
                                        StaffAttendanceView(geo: geo)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 10)
                                                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                            )
                                        
                                        Grid (alignment: .topLeading, verticalSpacing: geo.size.width * 0.036){
                                            GridRow{
//                                                StaffLateView(geo: geo)
                                                
                                                StaffProgressBarView(
                                                    title: languageManager.localizedString(forKey: "late"),
                                                    maxCount: adminStatisticViewModel.adminStatisticModelAdminStats?.totalStaff ?? 0,
                                                    progressColor: Color(red: 1.0, green: 0.66, blue: 0.38),
                                                    count: adminStatisticViewModel.adminStatisticModelAdminStats?.staffLate ?? 0,
                                                    geo: geo
                                                )
                                            }
                                            
                                            GridRow{
                                                StaffProgressBarView(
                                                    title: languageManager.localizedString(forKey: "absent"),
                                                    maxCount: adminStatisticViewModel.adminStatisticModelAdminStats?.totalStaff ?? 0,
                                                    progressColor: Color(red: 249/255, green: 99/255, blue: 99/255),
                                                    count: adminStatisticViewModel.adminStatisticModelAdminStats?.staffAbsent ?? 0,
                                                    geo: geo
                                                )
                                            }
                                        }
                                        .frame(height: geo.size.width * 0.46)
                                        .task {
                                            await adminStatisticViewModel.fetchAdminStatistic()
                                        }
                                    }
                                }
                            }
                            .padding(14)
                            .background(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .fill(colorScheme == .light ? Color.whi : Color(uiColor: .secondarySystemGroupedBackground))
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .stroke(Color.gray.opacity(colorScheme == .dark ? 0.15 : 0.08), lineWidth: 1)
                            )
                            .shadow(
                                color: Color.black.opacity(colorScheme == .dark ? 0.35 : 0.08),
                                radius: 16,
                                x: 0,
                                y: 8
                            )
                            
// ------------------------- MARK: - Today Request Permision -------------------------
                            VStack (alignment: .leading){
                                Text(languageManager.localizedString(forKey: "today_request_permission"))
                                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                                                
                                VStack (spacing: 15){
                                    if todayRequestPerViewModel.isLoading {
                                        SkeletonCardRequestView()
                                    }else if todayRequestPerViewModel.todayRequestPerModelItem.isEmpty {
                                        EmptyDataView(geo: geo)
                                    }else {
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
                                                }
                                            }
                                        }
                                    }
                                }
                                .padding(.bottom)
                                .task {
                                    await todayRequestPerViewModel.fetchTodayRequestPermission(page: 1, size: 20)
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .scrollIndicators(.hidden)
            .refreshable {
                await adminStatisticViewModel.fetchAdminStatistic()
                await todayRequestPerViewModel.fetchTodayRequestPermission(page: 1, size: 10)
            }

        }
    }
    
}

#Preview {
//    HomeView(isUnlocked: .constant(true))
    ContentView()
        .environmentObject(LanguageManager.shared)
}
