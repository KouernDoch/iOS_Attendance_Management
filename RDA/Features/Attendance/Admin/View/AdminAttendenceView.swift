import SwiftUI
import Foundation

struct AdminAttendenceView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @EnvironmentObject var profileViewModel: ProfileAdminViewModel
    @StateObject private var adminViewModel = AdminAttendanceViewModel()
    @StateObject private var adminSheetViewModel = AdminSheetViewModel()
    @State private var userRoles: UserRoles = .admin
    @State private var isPresented: Bool = false
    @State private var isLoading = true
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    @FocusState private var isKeyboardShowing: Bool
    
    @StateObject var alert = NativeAlertManager.shared
    
    private func shouldDisplayUser(_ item: AdminAttendanceItem) -> Bool {
        return true
    }
    
    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                ZStack {
                    VStack {
                        HeaderComponentView(userRoles: $userRoles, geometry: geometry)
                            .environmentObject(profileViewModel)
                        DateSelect { selectedMonth in
                            if adminViewModel.selectedMonthNumber != selectedMonth {
                                print("Filtering by month: \(selectedMonth)")
                                Task {
                                    isLoading = true
                                    await adminViewModel.filterByMonth(selectedMonth)
                                    isLoading = false
                                }
                            }
                        }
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
                                            .focused($isKeyboardShowing)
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
                                .onTapGesture{
                                    isKeyboardShowing = true
                                }
                            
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
//                                    Text("Design filter view")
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
                        
                        List {
//                            DateSelect { selectedMonth in
//                                if adminViewModel.selectedMonthNumber != selectedMonth {
//                                    print("Filtering by month: \(selectedMonth)")
//                                    Task {
//                                        isLoading = true
//                                        await adminViewModel.filterByMonth(selectedMonth)
//                                        isLoading = false
//                                    }
//                                }
//                                
//                            }
//                            .listRowInsets(EdgeInsets())
//                            .listRowSeparator(.hidden)
//                            .listRowBackground(Color.clear)
                           
//                        ScrollView {
                            
//                            if userRoles == .admin {
//                                HStack {
//                                    ZStack(alignment: .leading) {
//                                        if adminViewModel.searchText.isEmpty {
//                                            Text(languageManager.localizedString(forKey: "search_anything"))
//                                                .foregroundColor(colorScheme == .dark ? .white.opacity(0.7) : .gray)
//                                                .padding(.leading, 62)
//                                                .font(.custom(languageManager.getFont(),
//                                                              size: geometry.size.width * 0.04))
//                                                .zIndex(1)
//                                        }
//                                        
//                                        HStack {
//                                            Image(systemName: "magnifyingglass")
//                                                .foregroundColor(.gray)
//                                                .padding(.leading, 20)
//                                            
//                                            TextField("", text: $adminViewModel.searchText)
//                                                .focused($isKeyboardShowing)
//                                                .font(.custom(languageManager.getFont(),
//                                                              size: geometry.size.width * 0.04))
//                                                .foregroundColor(colorScheme == .dark ? .white : .black)
//                                                .padding(15)
//                                        }
//                                        .background(
//                                            RoundedRectangle(cornerRadius: 25)
//                                                .fill(colorScheme == .light ? Color.white : Color(.systemGray6))
//                                                .shadow(color: .black.opacity(0.09), radius: 1, x: 0, y: 0)
//                                        )
//                                    }
//                                    .padding(.horizontal)
//                                    .onTapGesture{
//                                        isKeyboardShowing = true
//                                    }
//                                
//                                    Image(colorScheme == .light ? "Filter" : "BlueFilter")
//                                        .resizable()
//                                        .scaledToFit()
//                                        .frame(width: geometry.size.width * 0.05)
//                                        .padding(.trailing)
//                                        .onTapGesture {
//                                            isPresented = true
//                                        }
//                                }
//                                .sheet(isPresented: $isPresented) {
//                                    AdminSheetView(
//                                        viewModel: adminSheetViewModel,
//                                        geometry: geometry
//                                    ) { role, classId, attendanceStatus, fromDate, toDate in
//                                        Task {
//                                            isLoading = true
//                                            await adminViewModel.applyFilters(
//                                                role: role,
//                                                classId: classId,
//                                                attendanceStatus: attendanceStatus,
//                                                fromDate: fromDate,
//                                                toDate: toDate
//                                            )
//                                            isLoading = false
//                                        }
//                                    }
////                                    Text("Design filter view")
//                                    .presentationDetents([.height(geometry.size.height * 0.78)])
//                                    .presentationDragIndicator(.visible)
//                                }
//                                .padding(.vertical)
//                                .listRowInsets(EdgeInsets())
//                                .listRowSeparator(.hidden)
//                                .listRowBackground(Color.clear)
//                            }
                            
//                            HStack {
//                                Text(languageManager.localizedString(forKey: "list_attendance"))
//                                    .font(.custom(languageManager.getFont(),
//                                                  size: geometry.size.width * 0.047))
//                                Spacer()
//                            }
//                            .padding(.horizontal)
//                            .listRowInsets(EdgeInsets())
//                            .listRowSeparator(.hidden)
//                            .listRowBackground(Color.clear)
                            
                            if adminViewModel.isLoading {
                                ForEach(0..<4, id: \.self) { _ in
                                    SkeletonAttendanceCard()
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
                                                        adminViewModel.showCheckInConfirmation(
                                                            userId: da.attendanceUserDTO?.userID ?? "",
                                                            attendanceID: da.attendanceID
                                                        )
                                                    } label: {
                                                        Text(languageManager.localizedString(forKey: "check_in"))
                                                    }
                                                    .tint(Color.prime)
                                                }
                                            }
                                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                                if checkOutStatusText.contains("Miss") {
                                                    Button {
                                                        adminViewModel.showCheckOutConfirmation(
                                                            userId: da.attendanceUserDTO?.userID ?? "",
                                                            attendanceID: da.attendanceID
                                                        )
                                                    } label: {
                                                        Text(languageManager.localizedString(forKey: "check_out"))
                                                    }
                                                    .tint(Color.error)
                                                }
                                            }
                                            .listRowInsets(EdgeInsets())
                                            .listRowSeparator(.hidden)
                                            .listRowBackground(Color.clear)
                                            .disabled(adminViewModel.isProcessingAction)
                                            .opacity(adminViewModel.isProcessingAction ? 0.6 : 1.0)
                                            .onAppear {
                                                if let lastItem = displayData.last,
                                                   da.attendanceID == lastItem.attendanceID,
                                                   adminViewModel.hasMorePages,
                                                   !adminViewModel.isLoadingMore {
                                                    Task {
                                                        await adminViewModel.loadMoreAttendance()
                                                    }
                                                }
                                            }
                                        }
                                    }
                                    
                                    if adminViewModel.isLoadingMore {
                                        ForEach(0..<2, id: \.self) { _ in
                                            SkeletonAttendanceCard()
                                                .padding(.horizontal)
                                                .padding(.bottom)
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
                            await adminViewModel.refreshAttendance()
                        }
                    }
                    
//                    if adminViewModel.isProcessingAction {
//                        Color.black.opacity(0.3)
//                            .ignoresSafeArea()
//                        
//                        VStack(spacing: 16) {
//                            ProgressView()
//                                .scaleEffect(1.5)
//                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
//                            
//                            Text("Processing...")
//                                .foregroundColor(.white)
//                                .font(.custom(languageManager.getFont(), size: 16))
//                        }
//                        .padding(30)
//                        .background(Color.black.opacity(0.7))
//                        .cornerRadius(15)
//                    }
                    
//                    if let successMessage = adminViewModel.actionSuccessMessage {
//                        VStack {
//                            HStack {
//                                Image(systemName: "checkmark.circle.fill")
//                                    .foregroundColor(.green)
//                                Text(successMessage)
//                                    .foregroundColor(.white)
//                                    .font(.custom(languageManager.getFont(), size: 14))
//                            }
//                            .padding()
//                            .background(Color.black.opacity(0.8))
//                            .cornerRadius(10)
//                            .padding(.top, 60)
//                            
//                            Spacer()
//                        }
//                        .transition(.move(edge: .top).combined(with: .opacity))
//                        .animation(.easeInOut, value: adminViewModel.actionSuccessMessage)
//                    }
                }
            }
            .onChange(of: adminViewModel.searchText) { oldValue, newValue in
                if oldValue != newValue {
                    adminViewModel.updateSearchText(newValue)
                }
            }
        }
        .onTapGesture {
            self.hideKeyboard()
        }
        .task {
            await adminViewModel.loadInitialData()
        }
    }
}


/// New code

//struct AdminAttendenceView: View {
//    
//    @EnvironmentObject var languageManager: LanguageManager
//    @EnvironmentObject var profileViewModel: ProfileAdminViewModel
//    
//    @StateObject private var adminViewModel = AdminAttendanceViewModel()
//    @StateObject private var adminSheetViewModel = AdminSheetViewModel()
//    
//    @State private var userRoles: UserRoles = .admin
//    @State private var isPresented = false
//    
//    @FocusState private var isKeyboardShowing: Bool
//    @Environment(\.colorScheme) var colorScheme
//    
//    var body: some View {
//        NavigationStack {
//            GeometryReader { geometry in
//                ZStack {
//                    VStack {
//                        header(geometry)
//                        attendanceList(geometry)
//                    }
//                    
//                    processingOverlay
//                    successToast
//                }
//            }
//            .task { await adminViewModel.loadInitialData() }
//            .onChange(of: adminViewModel.searchText) { old, new in
//                if old != new { adminViewModel.updateSearchText(new) }
//            }
//        }
//        .onTapGesture { hideKeyboard() }
//    }
//}
//
//private extension AdminAttendenceView {
//    func header(_ geometry: GeometryProxy) -> some View {
//        HeaderComponentView(userRoles: $userRoles, geometry: geometry)
//            .environmentObject(profileViewModel)
//    }
//}
//private extension AdminAttendenceView {
//    
//    func attendanceList(_ geometry: GeometryProxy) -> some View {
//        List {
//            dateSelector
//                .clearRow()
//            
//            if userRoles == .admin {
//                searchBar(geometry)
//                    .clearRow()
//            }
//            
//            titleRow(geometry)
//                .clearRow()
//            
//            rows(geometry)
//        }
//        .scrollIndicators(.hidden)
//        .listStyle(.plain)
//        .refreshable {
//            await adminViewModel.refreshAttendance()
//        }
//        .sheet(isPresented: $isPresented) {
//            sheetView(geometry)
//        }
//    }
//}
//private extension AdminAttendenceView {
//    var dateSelector: some View {
//        DateSelect { selectedMonth in
//            if adminViewModel.selectedMonthNumber != selectedMonth {
//                Task { await adminViewModel.filterByMonth(selectedMonth) }
//            }
//        }
//    }
//}
//private extension AdminAttendenceView {
//    
//    func searchBar(_ geometry: GeometryProxy) -> some View {
//        HStack {
//            ZStack(alignment: .leading) {
//                if adminViewModel.searchText.isEmpty {
//                    Text(languageManager.localizedString(forKey: "search_anything"))
//                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.7) : .gray)
//                        .padding(.leading, 62)
//                        .font(.custom(languageManager.getFont(),
//                                      size: geometry.size.width * 0.04))
//                }
//                
//                HStack {
//                    Image(systemName: "magnifyingglass")
//                        .foregroundColor(.gray)
//                        .padding(.leading, 20)
//                    
//                    TextField("", text: $adminViewModel.searchText)
//                        .focused($isKeyboardShowing)
//                        .font(.custom(languageManager.getFont(),
//                                      size: geometry.size.width * 0.04))
//                        .padding(15)
//                }
//                .background(
//                    RoundedRectangle(cornerRadius: 25)
//                        .fill(colorScheme == .light ? .white : Color(.systemGray6))
//                )
//            }
//            .padding(.horizontal)
//            .onTapGesture { isKeyboardShowing = true }
//            
//            Image(colorScheme == .light ? "Filter" : "BlueFilter")
//                .resizable()
//                .scaledToFit()
//                .frame(width: geometry.size.width * 0.05)
//                .padding(.trailing)
//                .onTapGesture { isPresented = true }
//        }
//        .padding(.vertical)
//    }
//}
//private extension AdminAttendenceView {
//    func titleRow(_ geometry: GeometryProxy) -> some View {
//        HStack {
//            Text(languageManager.localizedString(forKey: "list_attendance"))
//                .font(.custom(languageManager.getFont(),
//                              size: geometry.size.width * 0.047))
//            Spacer()
//        }
//        .padding(.horizontal)
//    }
//}
//private extension AdminAttendenceView {
//    
//    func rows(_ geometry: GeometryProxy) -> some View {
//        Group {
//            if adminViewModel.isLoading {
//                skeletons(4)
//            } else {
//                let data = adminViewModel.searchText.isEmpty
//                ? (adminViewModel.adminPayload?.items ?? [])
//                : adminViewModel.filteredAttendanceData
//                
//                if data.isEmpty {
//                    EmptyCard()
//                        .frame(height: geometry.size.height)
//                } else {
//                    ForEach(data, id: \.attendanceID) { item in
//                        AdminAttendanceRow(item: item, geometry: geometry)
//                            .environmentObject(adminViewModel)
//                            .onAppear {
//                                paginationTrigger(item, data)
//                            }
//                    }
//                    
//                    if adminViewModel.isLoadingMore {
//                        skeletons(2)
//                    }
//                }
//            }
//        }
//    }
//    
//    func skeletons(_ count: Int) -> some View {
//        ForEach(0..<count, id: \.self) { _ in
//            SkeletonAttendanceCard()
//                .padding(.horizontal)
//                .padding(.bottom)
//        }
//    }
//    
//    func paginationTrigger(_ item: AdminAttendanceItem,
//                           _ data: [AdminAttendanceItem]) {
//        guard let last = data.last else { return }
//        
//        if item.attendanceID == last.attendanceID &&
//            adminViewModel.hasMorePages &&
//            !adminViewModel.isLoadingMore {
//            Task { await adminViewModel.loadMoreAttendance() }
//        }
//    }
//}
//private extension AdminAttendenceView {
//    func sheetView(_ geometry: GeometryProxy) -> some View {
//        AdminSheetView(
//            viewModel: adminSheetViewModel,
//            geometry: geometry
//        ) { role, classId, attendanceStatus, fromDate, toDate in
//            Task {
//                await adminViewModel.applyFilters(
//                    role: role,
//                    classId: classId,
//                    attendanceStatus: attendanceStatus,
//                    fromDate: fromDate,
//                    toDate: toDate
//                )
//            }
//        }
//        .presentationDetents([.height(geometry.size.height * 0.78)])
//        .presentationDragIndicator(.visible)
//    }
//}
//private extension AdminAttendenceView {
//    @ViewBuilder
//    var processingOverlay: some View {
//        if adminViewModel.isProcessingAction {
//            Color.black.opacity(0.3).ignoresSafeArea()
//            
//            VStack(spacing: 16) {
//                ProgressView().scaleEffect(1.5)
//                Text("Processing...")
//                    .foregroundColor(.white)
//            }
//            .padding(30)
//            .background(Color.black.opacity(0.7))
//            .cornerRadius(15)
//        }
//    }
//}
//private extension AdminAttendenceView {
//    @ViewBuilder
//    var successToast: some View {
//        if let message = adminViewModel.actionSuccessMessage {
//            VStack {
//                HStack {
//                    Image(systemName: "checkmark.circle.fill")
//                        .foregroundColor(.green)
//                    Text(message)
//                        .foregroundColor(.white)
//                }
//                .padding()
//                .background(Color.black.opacity(0.8))
//                .cornerRadius(10)
//                .padding(.top, 60)
//                
//                Spacer()
//            }
//            .transition(.move(edge: .top).combined(with: .opacity))
//            .animation(.easeInOut, value: message)
//        }
//    }
//}
//extension View {
//    func clearRow() -> some View {
//        self
//            .listRowInsets(EdgeInsets())
//            .listRowSeparator(.hidden)
//            .listRowBackground(Color.clear)
//    }
//}
//
//struct AdminAttendanceRow: View {
//    
//    let item: AdminAttendanceItem
//    let geometry: GeometryProxy
//    
//    @EnvironmentObject var languageManager: LanguageManager
//    @EnvironmentObject var adminViewModel: AdminAttendanceViewModel
//    
//    var body: some View {
//        
//        let checkInStatusEnum  = AttendanceStatus(fromBackend: item.checkInStatus ?? "--", isCheckOut: false)
//        let checkOutStatusEnum = AttendanceStatus(fromBackend: item.checkOutStatus ?? "--", isCheckOut: true)
//        
//        let hasCheckOut = !(item.checkOutStatus ?? "").isEmpty
//        
//        let color = hasCheckOut
//        ? checkOutStatusEnum.color
//        : checkInStatusEnum.color
//        
//        let checkInStatusText  = checkInStatusEnum.text
//        let checkOutStatusText = hasCheckOut
//        ? checkOutStatusEnum.text
//        : checkOutStatusEnum.checkOutText
//        
//        AdminAttendanceCard(
//            fullName: item.attendanceUserDTO?.userName ?? "Unknown",
//            image: item.attendanceUserDTO?.imageURL ?? "AdminProfile",
//            info: item.attendanceUserDTO?.info ?? "No Info",
//            date: item.createAt ?? "--/--/--",
//            checkInTime: item.checkIn ?? "--:--",
//            checkInStatus: checkInStatusText,
//            checkOutTime: item.checkOut ?? "--:--",
//            checkOutStatus: checkOutStatusText,
//            color: color
//        )
//        .padding(.horizontal)
//        .padding(.bottom)
//        .swipeActions(edge: .leading, allowsFullSwipe: true) {
//            if checkInStatusText.contains("Miss") {
//                Button {
//                    adminViewModel.showCheckInConfirmation(
//                        userId: item.attendanceUserDTO?.userID ?? "",
//                        attendanceID: item.attendanceID
//                    )
//                } label: {
//                    Text(languageManager.localizedString(forKey: "check_in"))
//                }
//                .tint(Color.prime)
//            }
//        }
//        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
//            if checkOutStatusText.contains("Miss") {
//                Button {
//                    adminViewModel.showCheckOutConfirmation(
//                        userId: item.attendanceUserDTO?.userID ?? "",
//                        attendanceID: item.attendanceID
//                    )
//                } label: {
//                    Text(languageManager.localizedString(forKey: "check_out"))
//                }
//                .tint(Color.error)
//            }
//        }
//        .listRowInsets(EdgeInsets())
//        .listRowSeparator(.hidden)
//        .listRowBackground(Color.clear)
//        .disabled(adminViewModel.isProcessingAction)
//        .opacity(adminViewModel.isProcessingAction ? 0.6 : 1)
//    }
//}



#Preview {
    AdminAttendenceView()
        .environmentObject(LanguageManager.shared)
}
