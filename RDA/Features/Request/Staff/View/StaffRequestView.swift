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
    let tabNames: [String] = ["Leave", "Permission", "Overtime"]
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
        formatter.dateFormat = "yyyy-MM-dd"  // adjust depending on your API

        guard let startDate = formatter.date(from: start),
              let endDate = formatter.date(from: end) else {
            return "N/A"
        }

        let diff = Calendar.current.dateComponents([.day], from: startDate, to: endDate).day ?? 0
        return "\(abs(diff)) days"
    }

    @StateObject private var alertManager = NativeAlertManager.shared
    @State private var selectedFilterMonth : Int?
    var body: some View {
        GeometryReader { geo in
            NavigationStack {
                ZStack {
                    Color(colorScheme == .light ? Color.background : Color.clear)
                        .ignoresSafeArea(.all)
                    
                    VStack(spacing: 35){
                        VStack{
                            HeaderComponentView(userRoles: $userRoles, geometry: geo)
                            VStack {
                                DateSelect { selectedMonth in
                                    selectedFilterMonth = selectedMonth
                                    print("Filtering by month: \(selectedMonth)")
                                    leaveViewModel.getAllLeaveRequest(month: String(selectedMonth))
                                    permissionViewModel.getRequestPermission(month: String(selectedMonth))
                                }
                            }
                        }
                        VStack(spacing: 20) {
                            HStack(spacing: 10){
                                ForEach(tabNames.indices, id: \.self) { index in
                                    CustomTab(selectedTab: $tabname, tabName: tabNames[index])
                                }
                            }
                            .padding(4)
                            .background(Color("Background"))
                            .cornerRadius(12)
                            .shadow(radius: 3)
                            ScrollView(.vertical, showsIndicators: false){
                                LazyVGrid(columns: columns, spacing: 16) {
                                    
                                    if tabname == "Leave" {
                                        if(leaveViewModel.leaveRequestListResponse.isEmpty){
                                            Text("You don't have any leave request")
                                                .foregroundStyle(.primary)
                                        }
                                        ForEach(leaveViewModel.leaveRequestListResponse, id: \.leaveID){ item in
                                            NavigationLink(
                                                destination: StaffLeaveDetailRequestView(role: role, status: item.statusType, leaveId: item.leaveID, leaveViewModel: leaveViewModel)
                                            ){
                                                CustomRequestCard(title: item.leaveType.toReadableTitle(),desc: item.reason,date: item.startedDate,time: dateDifferenceInDays(start: item.startedDate, end: item.endedDate), status: .constant(item.statusType))
                                            }
                                        }
                                    }
                                    
                                    if(tabname == "Permission"){
                                        if(permissionViewModel.permissionResponseList.isEmpty){
                                            Text("You don't have any permission request")
                                                .foregroundStyle(.primary)
                                        }
                                        
                                        ForEach(permissionViewModel.permissionResponseList, id: \.permissionID) { item in
                                            NavigationLink(
                                                destination: StaffPermissionDetailRequestView(
                                                    role: role,
                                                    status: item.status,
                                                    permissionId: item.permissionID,
                                                    permissionViewModel: permissionViewModel
                                                )
                                            ) {
                                                CustomRequestCard(
                                                    title: item.categoryType.toReadableTitle(),
                                                    desc: item.reason,
                                                    date: item.requestDate,
                                                    time: item.requestTime ?? "2-hour",
                                                    status: .constant(item.status)
                                                )
                                            }
                                            .onAppear {
                                                permissionViewModel.loadMoreIfNeeded(currentItem: item, month: String(selectedFilterMonth ?? 0))
                                            }
                                        }
                                        
                                        if permissionViewModel.isLoadingMore {
                                            VStack(spacing: 12) {
//                                                ProgressView()
//                                                    .scaleEffect(1.2)
//                                                    .tint(.blue)
                                            
                                                Image("kru")
                                                    .resizable()
                                                    .frame(width: 40, height: 40)
                                                    .foregroundColor(.gray)
                                                    .clipShape(Circle())
                                                Text("Loading more permissions...")
                                                    .font(.subheadline)
                                                    .foregroundStyle(.secondary)
                                            }
                                            .frame(maxWidth: .infinity)
                                            .frame(height: 100)
                                            .background(Color(.systemBackground))
                                        }
                                    }
                                    
                                    if tabname == "Overtime" {
                                        if let items = staffOvertimeViewModel.listStaffOvertime?.items{
                                            if items.isEmpty {
                                                Text("You don't have any overtime request")
                                                    .foregroundStyle(.error)
                                            }
                                            ForEach(items, id: \.standbyInstructorId) { item in
                                                NavigationLink(
                                                    destination: StaffOvertimeDetailRequestView(
                                                        role: item.instructor?.userInfo.role ?? "Unknown role",
                                                        overtimeId: item.standbyInstructorId,
                                                        staffOvertimeViewModel: staffOvertimeViewModel
                                                    )
                                                ) {
                                                    CustomRequestCard(
                                                        title: "Overtime",
                                                        desc: item.objective,
                                                        date: item.dutyDate.formattedDutyDate(),
                                                        time: item.duration.formattedDuration(),
                                                        status: .constant(item.status),
                                                        isLoadingContent: staffOvertimeViewModel.isLoading
                                                    )
                                                }
                                            }
                                        }
                                    }
                                }
                                .padding(.vertical)
                                .id(tabname)
                                .id(refreshID)
                                .overlay {
                                    if permissionViewModel.isLoading {
                                        ZStack {
                                            Color.black.opacity(0.2)
                                                .ignoresSafeArea()
                                            
                                            VStack(spacing: 12) {
                                                ProgressView()
                                                    .scaleEffect(1.5)
                                                Text("Loading permissions...")
                                                    .font(.headline)
                                            }
                                            .padding(24)
                                            .background(Color(.systemBackground))
                                            .cornerRadius(12)
                                            .shadow(radius: 10)
                                        }
                                    }
                                }
                                .refreshable {
                                    permissionViewModel.refresh()
                                }
                                .onAppear {
                                    if permissionViewModel.permissionResponseList.isEmpty {
                                        permissionViewModel.getRequestPermission(month: "")
                                    }
                                }
                                
                                
                            }
                            .padding(.top, -8)
                        }
                        .padding(.horizontal)
                    }
                    .overlay(alignment: .bottomTrailing){
                        ZStack(alignment: .bottomTrailing){
                            if isPopup{
                                Color(.gra).opacity(0.5)
                                    .ignoresSafeArea(.all)
                            }
                            StaffPopupButton(
                                isPopup: $isPopup,
                                showOvertimeRequest: $showOvertimeRequest,
                                showLeaveRequest: $showLeaveRequest,
                                showPermissionRequest: $showPermissionRequest,
                                role: role, permissionViewModel: permissionViewModel,
                                leaveViewModel: leaveViewModel,
                                overtimeViewModel: staffOvertimeViewModel
                            )
                            .offset(y: 35)
                        }
                    }
                }
            }
            .overlay(alignment: .center){
                if leaveViewModel.isLoading {
                    ZStack {
                        Color.black.opacity(0.2)
                            .ignoresSafeArea()
                        
                        VStack(spacing: 12) {
                            ProgressView()
                                .scaleEffect(1.5)
                            Text("Loading leave requests...")
                                .font(.headline)
                        }
                        .padding(24)
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                        .shadow(radius: 10)
                    }
                }
            }
            .onReceive(leaveViewModel.$leaveRequestListResponse){ newLeaveList in
                //                leaveViewModel.getAllLeaveRequest()
                //                refreshID = UUID()
            }
            .onChange(of: leaveViewModel.isPostSuccess) { oldValue, newValue in
                if newValue {
                    leaveViewModel.getAllLeaveRequest(month: "")
                    leaveViewModel.resetPostSuccess()
                }
            }
            .onChange(of: permissionViewModel.isPostSuccess){ oldValue, newValue in
                if newValue {
                    permissionViewModel.getRequestPermission(month: "")
                    permissionViewModel.isPostSuccess = false
                }
            }
            .onAppear {
                leaveViewModel.getAllLeaveRequest(month: "")
            }
            .onChange(of: tabname){ 
                if tabname == "Leave"{
                    leaveViewModel.getAllLeaveRequest(month: "")
                }
                if tabname == "Permission"{
                    permissionViewModel.getRequestPermission(month: "")
                }
            }
            .task {
                await staffOvertimeViewModel.getStaffOvertime()
            }
            .refreshable {
                await staffOvertimeViewModel.getStaffOvertime()
            }
        }
    }
}


#Preview {
    //ContentView()
    StaffRequestView()
        .environmentObject(LanguageManager.shared)
}
