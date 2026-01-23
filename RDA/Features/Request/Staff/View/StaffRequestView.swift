//
//  StaffRequestView.swift
//  RDA
//
//  Created by Eang Kimlong on 10/21/25.
//

import SwiftUI

struct StaffRequestView : View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    
    @State private var tabname: String = "Leave"
    let tabNames: [String] = ["Leave", "Overtime"]
    //let tabNames: [String] = ["Leave", "Permission", "Overtime"]
    @State private var isPopup: Bool = false
    @State private var showOvertimeRequest = false
    @State private var showLeaveRequest = false
    @State private var showPermissionRequest = false
    @State private var showFullScreen = false
    var role: UserRoles = .staff
    @State private var userRoles: UserRoles = .student
    let columns = [
        GridItem(.flexible())
    ]
    @StateObject var permissionViewModel : StaffPermissionViewModel = StaffPermissionViewModel()
    
    @StateObject var leaveViewModel: StaffLeaveRequestViewModel = StaffLeaveRequestViewModel()

    @StateObject var overtimeViewModel: OvertimeRequestViewModel = OvertimeRequestViewModel()

    @StateObject var staffOvertimeViewModel: StaffOvertimeViewModel = StaffOvertimeViewModel()
    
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
    
   
    

    @State private var selectedFilterMonth : Int?
    var body: some View {
        GeometryReader { geo in
            //            NavigationStack {
            ZStack {
                Color(colorScheme == .light ? Color.background : Color.clear)
                    .ignoresSafeArea(.all)
                
                VStack{
                    VStack{
                        HeaderComponentView(userRoles: $userRoles, geometry: geo)
                    }
                    Spacer()
                    Text("Comming Soon!")
                        .font(.system(size: 25))
                    Spacer()
                }}}
//                        ScrollView(.vertical, showsIndicators: false){
//                            VStack {
//                                VStack(alignment: .center) {
//                                    DateSelect { selectedMonth in
//                                        selectedFilterMonth = selectedMonth
//                                        print("Filtering by month: \(selectedMonth)")
//                                        leaveViewModel.getAllLeaveRequest(month: String(selectedMonth))
//                                        permissionViewModel.getRequestPermission(month: String(selectedMonth))
//                                        Task{
//                                            await staffOvertimeViewModel.getStaffOvertime(month: String(selectedMonth))
//                                        }
//                                    }
//                                }
//                                VStack{
//                                HStack(spacing: 10){
//                                    ForEach(tabNames.indices, id: \.self) { index in
//                                        CustomTab(selectedTab: $tabname, tabName: tabNames[index])
//                                    }
//                                }
//                                .padding(4)
//                                .background(colorScheme == .dark ? Color.black : Color.white)
//                                .cornerRadius(12)
//                                .overlay(
//                                    RoundedRectangle(cornerRadius: 12)
//                                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
//                                )
//                                    LazyVGrid(columns: columns, spacing: 16) {
//                                        
//                                        if tabname == "Leave" {
//                                            if leaveViewModel.isLoading && leaveViewModel.leaveRequestListResponse.isEmpty {
//                                                ForEach(0..<4, id: \.self) { _ in
//                                                    CustomRequestCardSkeleton()
//                                                }
//                                            } else if(leaveViewModel.leaveRequestListResponse.isEmpty){
//                                                EmptyCard()
//                                                    .frame(height: geo.size.height)
//                                                    .listRowSeparator(.hidden)
//                                                    .listRowBackground(Color.clear)
//                                            }
//                                            ForEach(leaveViewModel.leaveRequestListResponse, id: \.leaveID){ item in
//                                                NavigationLink(
//                                                    destination: StaffLeaveDetailRequestView(role: role, status: item.statusType, leaveId: item.leaveID, leaveViewModel: leaveViewModel)
//                                                ){
//                                                    CustomRequestCard(title: item.leaveType.toReadableTitle(),desc: item.reason,date: item.startedDate,time: dateDifferenceInDays(start: item.startedDate, end: item.endedDate), status: .constant(item.statusType))
//                                                }
//                                                .onAppear {
//                                                    
//                                                    if leaveViewModel.shouldLoadMore(currentItem: item) {
//                                                        leaveViewModel.loadMoreLeaveRequests(month: String(selectedFilterMonth ?? 0))
//                                                    }
//                                                }
//                                            }
//                                            if leaveViewModel.isLoadingMore {
//                                                ForEach(0..<2, id: \.self) { _ in
//                                                    CustomRequestCardSkeleton()
//                                                }
//                                                
//                                            }
//                                        }
//                                        
//                                        //                                    if tabname == "Permission" {
//                                        //                                        if permissionViewModel.permissionResponseList.isEmpty && !permissionViewModel.isLoading {
//                                        //                                            Text("You don't have any permission request")
//                                        //                                                .foregroundStyle(.primary)
//                                        //                                        }
//                                        //
//                                        //                                        ForEach(permissionViewModel.permissionResponseList, id: \.permissionID) { item in
//                                        //                                            NavigationLink(
//                                        //                                                destination: StaffPermissionDetailRequestView(
//                                        //                                                    role: role,
//                                        //                                                    status: item.status,
//                                        //                                                    permissionId: item.permissionID,
//                                        //                                                    permissionViewModel: permissionViewModel
//                                        //                                                )
//                                        //                                            ) {
//                                        //                                                CustomRequestCard(
//                                        //                                                    title: item.categoryType.toReadableTitle(),
//                                        //                                                    desc: item.reason,
//                                        //                                                    date: item.requestDate,
//                                        //                                                    time: (item.requestTime ?? "2-hour").toAMPM(),
//                                        //                                                    status: .constant(item.status)
//                                        //                                                )
//                                        //                                            }
//                                        //                                            .onAppear {
//                                        //                                                // Use updated pagination method
//                                        //                                                if permissionViewModel.shouldLoadMorePermissions(currentItem: item) {
//                                        //                                                    permissionViewModel.loadMorePermissions(month: String(selectedFilterMonth ?? 0))
//                                        //                                                }
//                                        //                                            }
//                                        //                                        }
//                                        //
//                                        //                                        // Show skeleton cards while loading more
//                                        //                                        if permissionViewModel.isLoadingMore {
//                                        //                                            ForEach(0..<2, id: \.self) { _ in
//                                        //                                                CustomRequestCardSkeleton()
//                                        //                                            }
//                                        //                                        }
//                                        //                                    }
//                                        
//                                        
//                                        if tabname == "Overtime" {
//                                            if (staffOvertimeViewModel.isLoading || staffOvertimeViewModel.pagination == nil) && staffOvertimeViewModel.staffOvertimeList.isEmpty {
//                                                ForEach(0..<4, id: \.self) { _ in
//                                                    CustomRequestCardSkeleton()
//                                                }
//                                            } else if staffOvertimeViewModel.staffOvertimeList.isEmpty {
//                                                EmptyCard()
//                                                    .frame(height: geo.size.height)
//                                                    .listRowSeparator(.hidden)
//                                                    .listRowBackground(Color.clear)
//                                            } else {
//                                                ForEach(staffOvertimeViewModel.staffOvertimeList, id: \.standbyInstructorId) { item in
//                                                    NavigationLink(
//                                                        destination: StaffOvertimeDetailRequestView(
//                                                            role: item.instructor?.first?.userInfo.role ?? "Unknown role",
//                                                            status: item.status,
//                                                            overtimeId: item.standbyInstructorId,
//                                                            staffOvertimeViewModel: staffOvertimeViewModel
//                                                        )
//                                                    ) {
//                                                        CustomRequestCard(
//                                                            title: "Overtime",
//                                                            desc: item.objective ?? "",
//                                                            date: item.dutyDate.formattedDutyDate(),
//                                                            time: item.duration?.formattedDuration() ?? "--:--",
//                                                            status: .constant(item.status),
//                                                            isLoadingContent: staffOvertimeViewModel.isLoading
//                                                        )
//                                                    }
//                                                    .task {
//                                                        // Trigger pagination when scrolling near the end
//                                                        await staffOvertimeViewModel.loadMoreStaffOvertimeIfNeeded(currentItem: item)
//                                                    }
//                                                }
//                                                // Loading indicator at bottom when loading more pages
//                                                if staffOvertimeViewModel.isLoadingMore {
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
//                                .padding([.top, .horizontal])
//                                .id(tabname)
//                                .id(refreshID)
//                            }
//                            .onAppear {
//                                if permissionViewModel.permissionResponseList.isEmpty {
//                                    permissionViewModel.getRequestPermission(month: String(selectedFilterMonth ?? 0))
//                                }
//                            }
//                        }
//                        .refreshable {
//                            await staffOvertimeViewModel.getStaffOvertime(month: String(selectedFilterMonth ?? 0))
//                            permissionViewModel.getRequestPermission(month: String(selectedFilterMonth ?? 0))
//                            leaveViewModel.getAllLeaveRequest(month: String(selectedFilterMonth ?? 0))
//                        }
//                    }
//                    .overlay(alignment: .bottomTrailing){
//                        ZStack(alignment: .bottomTrailing){
//                            if isPopup{
//                                Color(.gra).opacity(0.5)
//                                    .ignoresSafeArea(.all)
//                            }
//                            StaffPopupButton(
//                                isPopup: $isPopup,
//                                showOvertimeRequest: $showOvertimeRequest,
//                                showLeaveRequest: $showLeaveRequest,
//                                showPermissionRequest: $showPermissionRequest,
//                                role: role, permissionViewModel: permissionViewModel,
//                                leaveViewModel: leaveViewModel,
//                                overtimeViewModel: staffOvertimeViewModel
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
//
//            .onChange(of: leaveViewModel.isPostSuccess) { oldValue, newValue in
//                if newValue {
//                    leaveViewModel.getAllLeaveRequest(month: String(selectedFilterMonth ?? 0))
//                    leaveViewModel.resetPostSuccess()
//                }
//            }
//            .onChange(of: permissionViewModel.isPostSuccess){ oldValue, newValue in
//                if newValue {
//                    permissionViewModel.getRequestPermission(month: String(selectedFilterMonth ?? 0))
//                    permissionViewModel.isPostSuccess = false
//                }
//            }
//            .onAppear {
//                // Initialize with current month if not set
//                if selectedFilterMonth == nil {
//                    selectedFilterMonth = Calendar.current.component(.month, from: Date())
//                }
//                leaveViewModel.getAllLeaveRequest(month: String(selectedFilterMonth ?? 0))
//            }
//            .onChange(of: tabname){ 
//                if tabname == "Leave"{
//                    leaveViewModel.getAllLeaveRequest(month: String(selectedFilterMonth ?? 0))
//                }
//                if tabname == "Permission"{
//                    permissionViewModel.getRequestPermission(month: String(selectedFilterMonth ?? 0))
//                }
//            }
//            .task {
//                await staffOvertimeViewModel.getStaffOvertime(month: String(selectedFilterMonth ?? 0))
//            }
//        }
        
    }
}


#Preview {
    //ContentView()
    StaffRequestView()
        .environmentObject(LanguageManager.shared)
}
