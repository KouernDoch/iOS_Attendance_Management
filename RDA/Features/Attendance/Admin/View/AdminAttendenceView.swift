import SwiftUI
import Foundation

struct AdminAttendenceView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @StateObject private var adminViewModel = AdminAttendanceViewModel()
    @StateObject private var adminSheetViewModel = AdminSheetViewModel()
    @State private var userRoles: UserRoles = .admin
    @State private var isPresented: Bool = false
    @State private var showAlert = false
    @State private var selectedAttendanceID: String?
    @State private var isCheckInAction = true
    @State private var isLoading = true
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    
    private func shouldDisplayUser(_ item: AdminAttendanceItem) -> Bool {
        return true
    }
    
    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                VStack {
                    HeaderComponentView(userRoles: $userRoles, geometry: geometry)
                    
                    List {
                        DateSelect { selectedMonth in
                            print("Filtering by month: \(selectedMonth)")
                            Task {
                                isLoading = true
                                await adminViewModel.filterByMonth(selectedMonth)
                                isLoading = false
                            }
                        }
                        .listRowInsets(EdgeInsets())
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        
                        if userRoles == .admin {
                            HStack {
                                ZStack(alignment: .leading) {
                                    if adminViewModel.searchText.isEmpty {
                                        Text(languageManager.localizedString(forKey: "search_anything"))
                                            .foregroundColor(colorScheme == .dark ? .white.opacity(0.7) : .gray)
                                            .padding(.leading, 62)
                                            .font(.custom(languageManager.getFont(),
                                                          size: geometry.size.width * 0.04))
                                            .zIndex(1)
                                    }
                                    
                                    HStack {
                                        Image(systemName: "magnifyingglass")
                                            .foregroundColor(.gray)
                                            .padding(.leading, 20)
                                        
                                        TextField("", text: $adminViewModel.searchText)
                                            .font(.custom(languageManager.getFont(),
                                                          size: geometry.size.width * 0.04))
                                            .foregroundColor(colorScheme == .dark ? .white : .black)
                                            .padding(15)
                                    }
                                    .background(
                                        RoundedRectangle(cornerRadius: 25)
                                            .fill(colorScheme == .light ? Color.white : Color(.systemGray6))
                                            .shadow(color: .black.opacity(0.09), radius: 1, x: 0, y: 0)
                                    )
                                }
                                .padding(.horizontal)
                                
                                Image(colorScheme == .light ? "Filter" : "BlueFilter")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: geometry.size.width * 0.05)
                                    .padding(.trailing)
                                    .onTapGesture {
                                        isPresented = true
                                    }
                            }
                            .sheet(isPresented: $isPresented) {
                                AdminSheetView(
                                    viewModel: adminSheetViewModel,
                                    geometry: geometry
                                ) { role, classId, attendanceStatus, fromDate, toDate in
                                    Task {
                                        isLoading = true
                                        await adminViewModel.applyFilters(
                                            role: role,
                                            classId: classId,
                                            attendanceStatus: attendanceStatus,
                                            fromDate: fromDate,
                                            toDate: toDate
                                        )
                                        isLoading = false
                                    }
                                }
                                .presentationDetents([.height(geometry.size.height * 0.78)])
                                .presentationDragIndicator(.visible)
                            }
                            .padding(.vertical)
                            .listRowInsets(EdgeInsets())
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                        }
                        
                        HStack {
                            Text(languageManager.localizedString(forKey: "list_attendance"))
                                .font(.custom(languageManager.getFont(),
                                              size: geometry.size.width * 0.047))
                            Spacer()
                        }
                        .padding(.horizontal)
                        .listRowInsets(EdgeInsets())
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        
                        if isLoading {
                            ForEach(0..<5, id: \.self) { _ in
                                SkeletonAttendanceCard(geometry: geometry)
                                    .padding(.horizontal)
                                    .padding(.bottom)
                                    .listRowInsets(EdgeInsets())
                                    .listRowSeparator(.hidden)
                                    .listRowBackground(Color.clear)
                            }
                        } else {
                            let displayData = adminViewModel.searchText.isEmpty ?
                                              (adminViewModel.adminPayload?.items ?? []) :
                                              adminViewModel.filteredAttendanceData
                            
                            if !displayData.isEmpty {
                                ForEach(displayData, id: \.attendanceID) { da in
                                    let shouldDisplay = shouldDisplayUser(da)
                                    
                                    if shouldDisplay {
                                        let checkInStatusEnum = AttendanceStatus(fromBackend: da.checkInStatus ?? "--", isCheckOut: false)
                                        let checkOutStatusEnum = AttendanceStatus(fromBackend: da.checkOutStatus ?? "--", isCheckOut: true)
                                        let hasCheckOut = !(da.checkOutStatus ?? "").isEmpty
                                        let color = hasCheckOut ? checkOutStatusEnum.color : checkInStatusEnum.color
                                        let checkInStatusText = checkInStatusEnum.text
                                        let checkOutStatusText = hasCheckOut ? checkOutStatusEnum.text : checkOutStatusEnum.checkOutText
                                        
                                        AdminAttendanceCard(
                                            fullName: da.attendanceUserDTO?.userName ?? "Unknown",
                                            image: (da.attendanceUserDTO?.imageURL) ?? "AdminProfile",
                                            info: da.attendanceUserDTO?.info ?? "No Info",
                                            date: da.createAt ?? "--/--/--",
                                            checkInTime: da.checkIn ?? "--:--",
                                            checkInStatus: checkInStatusText,
                                            checkOutTime: da.checkOut ?? "--:--",
                                            checkOutStatus: checkOutStatusText,
                                            color: color
                                        )
                                        .padding(.horizontal)
                                        .padding(.bottom)
                                        .swipeActions(edge: .leading, allowsFullSwipe: true) {
                                            if checkInStatusText.contains("Miss") {
                                                Button {
                                                    selectedAttendanceID = da.attendanceID
                                                    isCheckInAction = true
                                                    showAlert = true
                                                } label: {
                                                    Text(languageManager.localizedString(forKey: "check_in"))
                                                }
                                                .tint(Color.prime)
                                            }
                                        }
                                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                            if checkOutStatusText.contains("Miss") {
                                                Button {
                                                    selectedAttendanceID = da.attendanceID
                                                    isCheckInAction = false
                                                    showAlert = true
                                                } label: {
                                                    Text(languageManager.localizedString(forKey: "check_out"))
                                                }
                                                .tint(Color.error)
                                            }
                                        }
                                        .listRowInsets(EdgeInsets())
                                        .listRowSeparator(.hidden)
                                        .listRowBackground(Color.clear)
                                    }
                                }
                            } else {
                                EmptyCard()
                                    .frame(height: geometry.size.height)
                                    .listRowSeparator(.hidden)
                                    .listRowBackground(Color.clear)
                            }
                        }
                    }
                    .scrollIndicators(.hidden)
                    .listStyle(.plain)
                    .refreshable {
                        await adminViewModel.allAttendance()
                    }
                }
            }
            .onChange(of: adminViewModel.searchText) { _, newValue in
                adminViewModel.updateSearchText(newValue)
            }
        }
        .onTapGesture {
            self.hideKeyboard()
        }
        .alert(isPresented: $showAlert) {
            Alert(
                title: Text(languageManager.localizedString(forKey: "confirm_action")),
                message: Text("Are your sure to change to \(isCheckInAction ? "check-in" : "check-out") status"),
                primaryButton: .default(Text(languageManager.localizedString(forKey: "confirm"))) {
                    if let id = selectedAttendanceID {
                        if isCheckInAction {
                            adminViewModel.updateCheckInTime(for: id, to: "08:00")
                        } else {
                            adminViewModel.updateCheckOutTime(for: id, to: "17:00")
                        }
                    }
                },
                secondaryButton: .cancel()
            )
        }
        .task {
            isLoading = true
            await adminViewModel.allAttendance()
            isLoading = false
        }
    }
}

#Preview {
    AdminAttendenceView()
        .environmentObject(LanguageManager.shared)
}
