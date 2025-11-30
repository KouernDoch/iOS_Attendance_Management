//
//  AdminRequestView.swift
//  RDA
//
//  Created by Eang Kimlong on 10/20/25.
//

import SwiftUI
import Foundation
struct AdminRequestView : View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    
    @State private var tabname: String = "Leave"
    let tabNames: [String] = ["Leave","Permission", "Overtime"]
    @State private var isPopup: Bool = false
    @State private var showOvertimeRequest = false
    @State private var showLeaveRequest = false
    @State private var showPermissionRequest = false
    @State private var showFullScreen = false
    @State private var isPresented = false
    @State private var userRoles: UserRoles = .admin
    @State private var refreshID = UUID()
    @State private var isChangeStatus = false
    let columns = [
        GridItem(.flexible())
    ]
    

    
    @StateObject var adminPermissionViewModel: AdminPermissionViewModel = AdminPermissionViewModel()
    @StateObject var adminLeaveViewModel = AdminLeaveRequestViewModel()
    @StateObject var adminOTViewModel: AdminOvertimeViewModel = AdminOvertimeViewModel()

    @State private var selectedRole : String? = ""
    @State private var selectedStartDate : Date?
    @State private var selectedEndDate : Date?
    @State private var selectedShiftType : ShiftType?
    var body: some View {
        GeometryReader { geo in
            NavigationStack {
                ZStack {
                    Color(colorScheme == .light ? Color.background : Color.clear)
                        .ignoresSafeArea(.all)
                    
                    VStack(spacing: 35){
                        HeaderComponentView(userRoles: $userRoles, geometry: geo)
                        
                        ScrollView(.vertical, showsIndicators: false){
                            VStack(spacing: 20) {
                                HStack(spacing: 10){
                                    ForEach(tabNames, id: \.self){ item in
                                        CustomTab(selectedTab: $tabname, tabName: item)
                                    }
                                }
                                .padding(4)
                                .background(colorScheme == .dark ? Color.black : Color.white)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                )
                                .padding(.top, 8)
                                HStack{
                                    Text(tabname)
                                    Spacer()
                                    Button(action : {
                                        isPresented.toggle()
                                    }){
                                        Image("Filter")
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: geo.size.width * 0.05)
                                            .padding(.trailing)
                                    }
                                }
                                LazyVGrid(columns: columns, spacing: 16){
                                    if(tabname == "Leave"){
                                        if adminLeaveViewModel.isLoading && adminLeaveViewModel.adminLeaveRequestListResponse.isEmpty {
                                            ForEach(0..<4, id: \.self) { _ in
                                                CustomAdminRequestCardSkeleton()
                                            }
                                        } else if (adminLeaveViewModel.adminLeaveRequestListResponse.isEmpty){
                                            EmptyCard()
                                                .frame(height: geo.size.height)
                                                .listRowSeparator(.hidden)
                                                .listRowBackground(Color.clear)
                                        }
                                        ForEach(adminLeaveViewModel.adminLeaveRequestListResponse, id:\.leaveID){ item in
                                            
                                            NavigationLink(
                                                destination: LeaveDetailView(requestDetailType: "Leave Request" ,role: UserRoles.admin, leaveId: item.leaveID, adminLeaveViewModel: adminLeaveViewModel)
                                            ){
                                                CustomAdminRequestCard(
                                                    name: item.appUser.fullName,
                                                    title: (item.leaveType?.rawValue ?? "Leave Request").toReadableTitle(),
                                                    decs: item.reason,
                                                    imageProfile: item.appUser.userInfo.imageURL ?? "",
                                                    time: item.endedDate ,
                                                    date: item.startedDate,
                                                    role: item.appUser.userInfo.role,
                                                    status: .constant(item.statusType),
                                                    leaveID: item.leaveID,
                                                    adminPermissionViewModel: adminLeaveViewModel,
                                                    isChangeStatus: $isChangeStatus
                                                )
                                            }
                                        }
                                        //if leaveViewModel.isLoadingMore {
//                                            ForEach(0..<2, id: \.self) { _ in
//                                                CustomAdminRequestCardSkeleton()
//                                            }

                                        //}
                                    }
                                    
                                    if(tabname == "Permission"){
                                        if adminPermissionViewModel.isLoading && adminPermissionViewModel.adminPermissionListResponse.isEmpty {
                                            ForEach(0..<4, id: \.self) { _ in
                                                CustomAdminRequestCardSkeleton()
                                            }
                                        } else if (adminPermissionViewModel.adminPermissionListResponse.isEmpty){
                                            EmptyCard()
                                                .frame(height: geo.size.height)
                                                .listRowSeparator(.hidden)
                                                .listRowBackground(Color.clear)
                                        }
                                        ForEach(adminPermissionViewModel.adminPermissionListResponse, id: \.permissionID){ item in
                                            NavigationLink(
                                                destination: PermissionDetailView(role: UserRoles.admin, permissionId: item.permissionID, adminPermissionViewModel: adminPermissionViewModel)
                                            ){
                                                CustomAdminRequestCard( name: item.appUser.fullName, title: item.categoryType.toReadableTitle(), decs: item.reason, imageProfile: item.appUser.userInfo.imageURL ?? "", time: item.requestTime.toAMPM(), date: item.requestDate, role: item.appUser.userInfo.role, status: .constant(item.status), permissionID: item.permissionID , adminPermissionViewModel: adminPermissionViewModel,
                                                isChangeStatus: $isChangeStatus)
                                            }
                                        }
                                        
//                                        ForEach(0..<2, id: \.self) { _ in
//                                            CustomAdminRequestCardSkeleton()
//                                        }
                                        
                                    }
                                        
                                    
//                                    if(tabname == "Overtime"){
//                                        if (adminOTViewModel.overtimeResponseList.isEmpty && adminOTViewModel.overtimeStaffResponseList.isEmpty){
//                                            EmptyCard()
//                                                .frame(height: geo.size.height)
//                                                .listRowSeparator(.hidden)
//                                                .listRowBackground(Color.clear)
//                                        }
//                                        
//                                        ForEach(adminOTViewModel.overtimeResponseList, id:\.standbyInstructorID){ item in
//                                            if (item.totalStudentOvertimes >=  4 && item.isApproved == true){
//                                                NavigationLink(
//                                                    destination: OvertimeDetailView(role: userRoles,status: item.status, overtimeId: item.standbyInstructorID, adminOvertimeViewModel: adminOTViewModel)
//                                                ){
//                                                    CustomOvertimeCard(
//                                                        name: item.instructor.map { $0.fullName }.joined(separator: ", "),
//                                                        startTime: item.startTime.formattedTime(),
//                                                        endTime: item.endTime.formattedTime(),
//                                                        date: item.dutyDate.formattedDate(),
//                                                        member: String(item.totalStudentOvertimes),
//                                                        status: .constant(item.status),
//                                                        overtimeID: item.standbyInstructorID,
//                                                        adminOvertimeViewModel: adminOTViewModel,
//                                                        isApproved: item.isApproved
//                                                    )
//                                                }
//                                                .onAppear{
//                                                    if adminOTViewModel.shouldLoadMoreOT(currentItem: item){
//                                                        adminOTViewModel.loadMoreOTRequests()
//                                                    }
//                                                }
//                                            } else {
//                                                EmptyCard()
//                                                    .frame(height: geo.size.height)
//                                                    .listRowSeparator(.hidden)
//                                                    .listRowBackground(Color.clear)
//                                            }
//                                            
//                                        }
//                                        
//                                        ForEach(adminOTViewModel.overtimeStaffResponseList, id:\.standbyInstructorID){ item in
//                                            if(item.isApproved == false){
//                                                NavigationLink(
//                                                    destination: OvertimeDetailView(role: userRoles,status: item.status, overtimeId: item.standbyInstructorID, adminOvertimeViewModel: adminOTViewModel)
//                                                ){
//                                                    CustomOvertimeCard(
//                                                        name: item.instructor.map { $0.fullName }.joined(separator: ", "),
//                                                        startTime: item.startTime.formattedTime(),
//                                                        endTime: item.endTime.formattedTime(),
//                                                        date: item.dutyDate.formattedDate(),
//                                                        member: String(item.totalStudentOvertimes),
//                                                        status: .constant(item.status),
//                                                        overtimeID: item.standbyInstructorID,
//                                                        adminOvertimeViewModel: adminOTViewModel,
//                                                        isApproved: item.isApproved,
//                                                    )
//                                                }
//                                                .onAppear{
//                                                    if adminOTViewModel.shouldLoadMoreStaffOT(currentItem: item){
//                                                        adminOTViewModel.loadMoreStaffOTRequests(date: Date().toRequestDateStringFormat())
//                                                    }
//                                                }
//                                            } 
//                                        }
//                                        if adminOTViewModel.isLoadingMore || adminOTViewModel.isLoadingMoreST{
//                                            ForEach(0..<2, id: \.self) { _ in
//                                                CustomOvertimeCardSkeleton()
//                                            }
//                                        }
//                                        
//                                    }
                                    if(tabname == "Overtime"){
                                        let approvedOvertimes = adminOTViewModel.overtimeResponseList.filter {
                                            $0.totalStudentOvertimes >= 4 && $0.isApproved == true
                                        }
                                        let unapprovedStaffOvertimes = adminOTViewModel.overtimeStaffResponseList.filter {
                                            $0.isApproved == false
                                        }
                                        
                                        // Show skeleton when loading or when data hasn't been loaded yet (both lists empty and response is nil)
                                        let hasNotLoadedData = adminOTViewModel.overtimeResponse == nil && approvedOvertimes.isEmpty && unapprovedStaffOvertimes.isEmpty
                                        if (adminOTViewModel.isLoading || hasNotLoadedData) && approvedOvertimes.isEmpty && unapprovedStaffOvertimes.isEmpty {
                                            ForEach(0..<4, id: \.self) { _ in
                                                CustomOvertimeCardSkeleton()
                                            }
                                        } else if approvedOvertimes.isEmpty && unapprovedStaffOvertimes.isEmpty {
                                            EmptyCard()
                                                .frame(height: geo.size.height)
                                                .listRowSeparator(.hidden)
                                                .listRowBackground(Color.clear)
                                        }
                                        
                                        // Show approved overtimes (>= 4 students)
                                        ForEach(approvedOvertimes, id: \.standbyInstructorID) { item in
                                            NavigationLink(
                                                destination: OvertimeDetailView(
                                                    role: userRoles,
                                                    status: item.status,
                                                    overtimeId: item.standbyInstructorID,
                                                    adminOvertimeViewModel: adminOTViewModel
                                                )
                                            ) {
                                                CustomOvertimeCard(
                                                    name: item.instructor.map { $0.fullName }.joined(separator: ", "),
                                                    startTime: item.startTime.formattedTime(),
                                                    endTime: item.endTime.formattedTime(),
                                                    date: item.dutyDate.formattedDate(),
                                                    member: String(item.totalStudentOvertimes),
                                                    status: .constant(item.status),
                                                    overtimeID: item.standbyInstructorID,
                                                    adminOvertimeViewModel: adminOTViewModel,
                                                    isApproved: item.isApproved
                                                )
                                            }
                                            .onAppear {
                                                if adminOTViewModel.shouldLoadMoreOT(currentItem: item) {
                                                    adminOTViewModel.loadMoreOTRequests()
                                                }
                                            }
                                        }
                                        
                                        // Show unapproved staff overtimes
                                        ForEach(unapprovedStaffOvertimes, id: \.standbyInstructorID) { item in
                                            NavigationLink(
                                                destination: OvertimeDetailView(
                                                    role: userRoles,
                                                    status: item.status,
                                                    overtimeId: item.standbyInstructorID,
                                                    adminOvertimeViewModel: adminOTViewModel
                                                )
                                            ) {
                                                CustomOvertimeCard(
                                                    name: item.instructor.map { $0.fullName }.joined(separator: ", "),
                                                    startTime: item.startTime.formattedTime(),
                                                    endTime: item.endTime.formattedTime(),
                                                    date: item.dutyDate.formattedDate(),
                                                    member: String(item.totalStudentOvertimes),
                                                    status: .constant(item.status),
                                                    overtimeID: item.standbyInstructorID,
                                                    adminOvertimeViewModel: adminOTViewModel,
                                                    isApproved: item.isApproved
                                                )
                                            }
                                            .onAppear {
                                                if adminOTViewModel.shouldLoadMoreStaffOT(currentItem: item) {
                                                    adminOTViewModel.loadMoreStaffOTRequests(date: Date().toRequestDateStringFormat())
                                                }
                                            }
                                        }
                                        
                                        // Loading skeleton
                                        if adminOTViewModel.isLoadingMore || adminOTViewModel.isLoadingMoreST {
                                            ForEach(0..<2, id: \.self) { _ in
                                                CustomOvertimeCardSkeleton()
                                            }
                                        }
                                    }
                                }
                                .padding(.vertical)
                            }
                            .padding(.horizontal)
                        }
                        .refreshable {
                            adminOTViewModel.getAllOTRequest()
                            adminOTViewModel.getAllStaffOTRequest(
                                date: Date().toRequestDateStringFormat()
                            )
                            adminLeaveViewModel.getAllRequestLeave(roleType: selectedRole ?? "".uppercased(), startDate: selectedStartDate?.toRequestDateString(), endDate: selectedEndDate?.toRequestDateString(),classId: nil , shiftType: selectedShiftType?.rawValue.uppercased())
                            adminPermissionViewModel.getRequestPermission(roleType: "", requestDate: "", statusType: "", categoryType: "")
                        }
                        .id(tabname)
                        .sheet(isPresented: $isPresented){
                            ZStack{
                                Color.whi.ignoresSafeArea()
                                if(tabname == "Permission"){
                                    PermissionButtonSheet(permissionViewModel: adminPermissionViewModel, geometry: geo)
                                        .presentationDetents([.height(600)])
                                        .presentationDragIndicator(.visible)
                                }
                                if(tabname == "Leave"){
                                    LeaveRequestButtonSheet(adminLeaveViewModel: adminLeaveViewModel, geometry: geo)
                                        .presentationDetents([.height(500)])
                                        .presentationDragIndicator(.visible)
                                }
                                if(tabname == "Overtime"){
                                    OvertimeButtonSheet(overtimeViewModel: adminOTViewModel, geometry: geo )
                                        .presentationDetents([.height(600)])
                                        .presentationDragIndicator(.visible)
                                }
                            }
                        }
                    }
                }
                .onTapGesture {
                    withAnimation(.bouncy){
                        isPopup = false
                    }
                }
            }
            .tabSwipeGesture(selectedTab: $tabname, tabNames: tabNames)
            .onChange(of: adminLeaveViewModel.isUpdateSuccess) { oldValue, newValue in
                if newValue {
                    adminLeaveViewModel.getAllRequestLeave(
                        roleType: selectedRole ?? "".uppercased(),
                        startDate: selectedStartDate?.toRequestDateString(),
                        endDate: selectedEndDate?.toRequestDateString(),
                        classId: nil,
                        shiftType: selectedShiftType?.rawValue.uppercased()
                    )
                    adminLeaveViewModel.resetUpdateSuccess()
                }
            }
            .onChange(of: adminOTViewModel.isUpdateStatusSuccess) { oldValue, newValue in
                if newValue {
                    adminOTViewModel.getAllOTRequest()
                    adminOTViewModel.resetUpdateSuccess()
                }
            }
            .onChange(of: adminPermissionViewModel.isUpdateStatusSuccess) { oldValue, newValue in
                if newValue {
                    adminPermissionViewModel.getRequestPermission(roleType: "", requestDate: "", statusType: "", categoryType: "")
                    adminPermissionViewModel.resetUpdateSuccess()
                }
            }
            .onChange(of: tabname){
                if tabname == "Permission" {
                    adminPermissionViewModel.getRequestPermission(roleType: "", requestDate: "", statusType: "", categoryType: "")
                }
                if tabname == "Leave" {
                    adminLeaveViewModel.getAllRequestLeave(roleType: selectedRole ?? "".uppercased(), startDate: selectedStartDate?.toRequestDateString(), endDate: selectedEndDate?.toRequestDateString(),classId: nil , shiftType: selectedShiftType?.rawValue.uppercased())
                }
                if tabname == "Overtime" {
                    adminOTViewModel.getAllOTRequest()
                    adminOTViewModel.getAllStaffOTRequest(
                        date: Date().toRequestDateStringFormat()
                    )
                }
            }
            .onAppear{
                if tabname == "Leave" && adminLeaveViewModel.adminLeaveRequestListResponse.isEmpty {
                    adminLeaveViewModel.getAllRequestLeave(roleType: selectedRole ?? "".uppercased(), startDate: selectedStartDate?.toRequestDateString(), endDate: selectedEndDate?.toRequestDateString(),classId: nil , shiftType: selectedShiftType?.rawValue.uppercased())
                }
            }
        }
    }
}


#Preview {
    //ContentView()
    AdminRequestView ()
        .environmentObject(LanguageManager.shared)
}

