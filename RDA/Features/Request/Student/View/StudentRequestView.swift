//
//  StudentRequestView.swift
//  RDA
//
//  Created by Eang Kimlong on 10/20/25.
//

import SwiftUI



struct StudentRequestView : View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    
    @State private var tabname: String = "Leave"
    let tabNames: [String] = ["Leave", "Permission", "Overtime"]
    @State private var isPopup: Bool = false
    @State private var showOvertimeRequest = false
    @State private var showLeaveRequest = false
    @State private var showPermissionRequest = false
    @State private var showFullScreen = false
    var role = "student"
    @State private var userRoles: UserRoles = .student
    
    let columns = [
        GridItem(.flexible())
    ]
    @StateObject var permissionViewModel : PermissionViewModel = PermissionViewModel()
    
    @StateObject var leaveViewModel: LeaveRequestViewModel = LeaveRequestViewModel()
    @StateObject var overtimeViewModel: OvertimeRequestViewModel = OvertimeRequestViewModel()
   
    @State private var refreshID = UUID()
    
    func dateDifferenceInDays(start: String, end: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMMM yyyy"
        
        guard let startDate = formatter.date(from: start),
              let endDate = formatter.date(from: end) else {
            return "N/A"
        }
        
        let diff = Calendar.current.dateComponents([.day], from: startDate, to: endDate).day ?? 0
        let totalDays = diff + 1
        
        return "\(totalDays) day" + (totalDays > 1 ? "s" : "")
    }

    @State private var selectedFilterMonth : String?
    var body: some View {
        GeometryReader { geo in
                ZStack {
                    Color(colorScheme == .light ? Color.background : Color.clear)
                        .ignoresSafeArea(.all)
                    
                    VStack{
                        VStack{
                            HeaderComponentView(userRoles: $userRoles, geometry: geo)
                        }
                        Spacer()
                        Text("Comming Soon!")
                        Spacer()
                    }
                }
            }
//        GeometryReader { geo in
//            NavigationStack {
//                ZStack {
//                    Color(colorScheme == .light ? Color.background : Color.clear)
//                        .ignoresSafeArea(.all)
//                    
//                    VStack{
//                        VStack{
//                            HeaderComponentView(userRoles: $userRoles, geometry: geo)
//                        }
//                        ScrollView(.vertical, showsIndicators: false){
//                            VStack{
//                                VStack(alignment: .center) {
//                                    DateSelect { selectedMonth in
//                                        selectedFilterMonth = String(selectedMonth)
//                                        print("Filtering by month: \(selectedMonth)")
//                                        leaveViewModel.getAllLeaveRequest(month: String(selectedMonth))
//                                        permissionViewModel.getRequestPermission(month: String(selectedMonth))
//                                        Task{
//                                            await overtimeViewModel.getMyOvertime(month: String(selectedMonth))
//                                        }
//                                    }
//                                }
//                                VStack{
//                                    HStack(spacing: 10){
//                                        ForEach(tabNames.indices, id: \.self) { index in
//                                            CustomTab(selectedTab: $tabname, tabName: tabNames[index])
//                                        }
//                                    }
//                                    .padding(4)
//                                    .background(colorScheme == .dark ? Color.black : Color.white)
//                                    .cornerRadius(12)
//                                    .overlay(
//                                        RoundedRectangle(cornerRadius: 12)
//                                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
//                                    )
//                                    LazyVGrid(columns: columns, spacing: 16) {
//                                        
//                                        if tabname == "Leave" {
//                                            if leaveViewModel.isLoading && leaveViewModel.leaveRequestListResponse.isEmpty {
//                                                ForEach(0..<4, id: \.self) { _ in
//                                                    CustomRequestCardSkeleton()
//                                                }
//                                            } else if leaveViewModel.leaveRequestListResponse.isEmpty {
//                                                EmptyCard()
//                                                    .frame(height: geo.size.height)
//                                                    .listRowSeparator(.hidden)
//                                                    .listRowBackground(Color.clear)
//                                            }
//                                            ForEach(leaveViewModel.leaveRequestListResponse, id: \.leaveID){ item in
//                                                NavigationLink(
//                                                    destination: LeaveDetailRequestView(role: userRoles, status: item.statusType, leaveId: item.leaveID, leaveViewModel: leaveViewModel)
//                                                ){
//                                                    CustomRequestCard(
//                                                        title: "Leave Request",
//                                                        desc: item.reason,date: item.startedDate,
//                                                        time: dateDifferenceInDays(start: item.startedDate, end: item.endedDate),
//                                                        status: .constant(item.statusType),
//                                                        isLoadingContent: leaveViewModel.isLoading
//                                                    )
//                                                }
//                                                .onAppear {
//                                                    if leaveViewModel.shouldLoadMore(currentItem: item) {
//                                                        leaveViewModel.loadMoreLeaveRequests(month: selectedFilterMonth ?? "")
//                                                    }
//                                                }
//                                            }
//                                            if leaveViewModel.isLoadingMore {
//                                                ForEach(0..<4, id: \.self) { _ in
//                                                    CustomRequestCardSkeleton()
//                                                }
//                                                
//                                            }
//                                        }
//                                        
//                                        if(tabname == "Permission"){
//                                            if permissionViewModel.isLoading && permissionViewModel.permissionResponseList.isEmpty {
//                                                ForEach(0..<4, id: \.self) { _ in
//                                                    CustomRequestCardSkeleton()
//                                                }
//                                            } else if permissionViewModel.permissionResponseList.isEmpty {
//                                                EmptyCard()
//                                                    .frame(height: geo.size.height)
//                                                    .listRowSeparator(.hidden)
//                                                    .listRowBackground(Color.clear)
//                                            }
//                                            
//                                            ForEach(permissionViewModel.permissionResponseList, id: \.permissionID){ item in
//                                                NavigationLink(
//                                                    destination: PermissionDetailRequestView(role: userRoles, status: item.status, permissionId: item.permissionID, permissionViewModel: permissionViewModel)
//                                                ){
//                                                    CustomRequestCard(
//                                                        title: item.categoryType?.toReadableTitle() ?? "Permission",
//                                                        desc: item.reason ?? "No reason provided",date: item.requestDate,
//                                                        time: item.requestTime?.toAMPM() ?? "2-hour",
//                                                        status: .constant(item.status),
//                                                        isLoadingContent: permissionViewModel.isLoading
//                                                    )
//                                                }
//                                                .onAppear {
//                                                    if permissionViewModel.shouldLoadMorePermissions(currentItem: item){
//                                                        permissionViewModel.loadMorePermissions(month: selectedFilterMonth ?? "")
//                                                    }
//                                                }
//                                                
//                                            }
//                                            if permissionViewModel.isLoadingMore {
//                                                ForEach(0..<4, id: \.self) { _ in
//                                                    CustomRequestCardSkeleton()
//                                                }
//                                            }
//                                        }
//                                        
//                                        if tabname == "Overtime" {
//                                            if (overtimeViewModel.isLoading || overtimeViewModel.pagination == nil) && overtimeViewModel.overtimeResponseList.isEmpty {
//                                                ForEach(0..<4, id: \.self) { _ in
//                                                    CustomRequestCardSkeleton()
//                                                }
//                                            } else if overtimeViewModel.overtimeResponseList.isEmpty {
//                                                EmptyCard()
//                                                    .frame(height: geo.size.height)
//                                                    .listRowSeparator(.hidden)
//                                                    .listRowBackground(Color.clear)
//                                            } else {
//                                                ForEach(overtimeViewModel.overtimeResponseList, id: \.overtimeID) { item in
//                                                    NavigationLink(
//                                                        destination: OvertimeDetailRequestView(
//                                                            role: role,
//                                                            status: item.status,
//                                                            overtimeId: item.overtimeID,
//                                                            overtimeViewModel: overtimeViewModel
//                                                        )
//                                                    ) {
//                                                        CustomRequestCard(
//                                                            title: "Overtime",
//                                                            desc: item.objective,
//                                                            date: item.requestTime,
//                                                            time: item.duration.formattedDuration(),
//                                                            status: .constant(item.status),
//                                                            isLoadingContent: overtimeViewModel.isLoading
//                                                        )
//                                                    }
//                                                    .task {
//                                                        // Trigger pagination when scrolling near the end
//                                                        await overtimeViewModel.loadMoreOvertimeIfNeeded(currentItem: item)
//                                                    }
//                                                }
//                                                // Loading indicator at bottom when loading more pages
//                                                if overtimeViewModel.isLoadingMore {
//                                                    HStack {
//                                                        Spacer()
//                                                        ProgressView()
//                                                            .padding()
//                                                        Spacer()
//                                                    }
//                                                }
//                                            }
//                                        }
//                                    }
//                                    .padding(.bottom)
//                                }
//                                .padding([.horizontal, .top])
//                                .id(tabname)
//                                .id(refreshID)
//                            }
////                            .padding(.horizontal)
//                        }
//                        .refreshable {
//                            leaveViewModel.getAllLeaveRequest(month: selectedFilterMonth ?? "")
//                            permissionViewModel.getRequestPermission(month: selectedFilterMonth ?? "")
//                            await overtimeViewModel.getMyOvertime(month: selectedFilterMonth ?? "")
//                        }
//                    }
//                    .overlay(alignment: .bottomTrailing){
//                        ZStack(alignment: .bottomTrailing){
//                            if isPopup{
//                                Color(.gra).opacity(0.5)
//                                    .ignoresSafeArea(.all)
//                            }
//                            PopupButton(
//                                isPopup: $isPopup,
//                                showOvertimeRequest: $showOvertimeRequest,
//                                showLeaveRequest: $showLeaveRequest,
//                                showPermissionRequest: $showPermissionRequest,
//                                role: userRoles, permissionViewModel: permissionViewModel,
//                                leaveViewModel: leaveViewModel,
//                                overtimeViewModel: overtimeViewModel
//                            )
//                            .offset(y: 35)
//                        }
//                    }
//                }
//                .onTapGesture {
//                    withAnimation(.bouncy){
//                        isPopup = false
//                    }
//                }
//            }
//            .tabSwipeGesture(selectedTab: $tabname, tabNames: tabNames)
//            .onChange(of: leaveViewModel.isPostSuccess) { oldValue, newValue in
//                if newValue {
//                    leaveViewModel.getAllLeaveRequest(month: selectedFilterMonth ?? "")
//                    leaveViewModel.isPostSuccess = false
//                }
//            }
//            .onChange(of: permissionViewModel.isPostSuccess){ oldValue, newValue in
//                if newValue {
//                    permissionViewModel.getRequestPermission(month: selectedFilterMonth ?? "")
//                    permissionViewModel.isPostSuccess = false
//                }
//            }
//            .onChange(of: permissionViewModel.isPostSuccess){ oldValue, newValue in
//                if newValue {
//                    permissionViewModel.getRequestPermission(month: selectedFilterMonth ?? "")
//                    permissionViewModel.isPostSuccess = false
//                }
//            }
//            
//            .onReceive(permissionViewModel.$deletePermissionResponse){ response in
//                if response?.status == "OK"{
//                    permissionViewModel.getRequestPermission(month: selectedFilterMonth ?? "")
//                    permissionViewModel.isPostSuccess = false
//                }
//                
//            }
//            .onAppear {
//                // Initialize with current month if not set
//                if selectedFilterMonth == nil {
//                    let currentMonth = Calendar.current.component(.month, from: Date())
//                    selectedFilterMonth = String(currentMonth)
//                }
//                if leaveViewModel.leaveRequestListResponse.isEmpty{
//                    leaveViewModel.getAllLeaveRequest(month: selectedFilterMonth ?? "")
//                }
//            }
//            .onChange(of: tabname){
//                if tabname == "Leave"{
//                    leaveViewModel.getAllLeaveRequest(month: selectedFilterMonth ?? "")
//                }
//                if tabname == "Permission"{
//                    permissionViewModel.getRequestPermission(month: selectedFilterMonth ?? "")
//                }
//                if tabname == "Overtime"{
//                    Task { await overtimeViewModel.getMyOvertime(month: selectedFilterMonth ?? "") }
//                }
//            }
//        }
    }
}


//#Preview {
//    //ContentView()
//    StudentRequestView()
//        .environmentObject(LanguageManager.shared)
//}
