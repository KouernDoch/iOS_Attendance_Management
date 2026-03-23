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
    
    @State private var tabname: String = "overtime"
//    let tabNames: [String] = ["leave","permission", "overtime"]
    let tabNames: [String] = ["leave", "overtime"]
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
        
//        GeometryReader { geo in
//                ZStack {
//                    Color(colorScheme == .light ? Color.background : Color.clear)
//                        .ignoresSafeArea(.all)
//                    
//                    VStack{
//                        VStack{
//                            HeaderComponentView(userRoles: $userRoles, geometry: geo)
//                        }
//                        Spacer()
//                        Text("Comming Soon!")
//                        Spacer()
//                    }
//                }
//            }
        GeometryReader { geo in
            NavigationStack {
                ZStack {
                    Color(colorScheme == .light ? Color.background : Color.clear)
                        .ignoresSafeArea(.all)
                    
                    VStack{
                        HeaderComponentView(userRoles: $userRoles, geometry: geo)
                        VStack{
                            HStack{
//                                Text(languageManager.localizedString(forKey: tabname))
                                HStack(spacing: 10){
                                    ForEach(tabNames, id: \.self){ item in
                                        CustomTab(selectedTab: $tabname, tabName: item)
                                    }
                                }
                                Spacer()
                                Button(action : {
                                    isPresented.toggle()
                                }){
                                    Image(colorScheme == .light ? "Filter" : "WhiteFilter")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: geo.size.width * 0.05)
                                }
                            }
                            .padding(.top ,14)
                            
//                            HStack(spacing: 10){
//                                ForEach(tabNames, id: \.self){ item in
//                                    CustomTab(selectedTab: $tabname, tabName: item)
//                                }
//                            }
//                            .padding(4)
                          
                        }
                        .padding()
                        
                        ScrollView(.vertical, showsIndicators: false){
                            VStack {
//                                HStack{
//                                    HStack(spacing: 10){
//                                        ForEach(tabNames, id: \.self){ item in
//                                            CustomTab(selectedTab: $tabname, tabName: item)
//                                        }
//                                        Button(action : {
//                                            isPresented.toggle()
//                                        }){
//                                            Image(colorScheme == .light ? "Filter" : "WhiteFilter")
//                                                .resizable()
//                                                .scaledToFit()
//                                                .frame(width: geo.size.width * 0.05)
//                                        }
//                                    }
//                                }
//                                .padding(4)
//                                .background(colorScheme == .dark ? Color.black : Color.white)
//                                .cornerRadius(12)
//                                .overlay(
//                                    RoundedRectangle(cornerRadius: 12)
//                                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
//                                )
//                                .padding(.top, 8)
//                                HStack{
//                                    Text(languageManager.localizedString(forKey: tabname))
//                                    Spacer()
//                                    Button(action : {
//                                        isPresented.toggle()
//                                    }){
//                                        Image(colorScheme == .light ? "Filter" : "WhiteFilter")
//                                            .resizable()
//                                            .scaledToFit()
//                                            .frame(width: geo.size.width * 0.05)
//                                    }
//                                }
//                                .padding(.top ,14)
                                
                                LazyVGrid(columns: columns, spacing: 16){
                                    if(tabname == "leave"){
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
                                            .onAppear{
                                                if adminLeaveViewModel.shouldLoadMoreRequestLeave(currentItem: item){
                                                    adminLeaveViewModel.loadMoreRequestLeave(
                                                        roleType: (adminLeaveViewModel.selectedRole?.rawValue.uppercased() ?? ""),
                                                        startDate: adminLeaveViewModel.selectedStartDate?.toRequestDateStringFormat(),
                                                        endDate: adminLeaveViewModel.selectedEndDate?.toRequestDateStringFormat(),
                                                        classId: nil ,
                                                        shiftType: adminLeaveViewModel.selectedShiftType?.rawValue.uppercased()
                                                    )
                                                }
                                            }
                                        }
                                        if adminLeaveViewModel.isLoadingMore {
                                            ForEach(0..<2, id: \.self) { _ in
                                                CustomAdminRequestCardSkeleton()
                                            }
                                        }
                                    }
//                                    
//                                    if(tabname == "permission"){
//                                        if adminPermissionViewModel.isLoading && adminPermissionViewModel.adminPermissionListResponse.isEmpty {
//                                            ForEach(0..<4, id: \.self) { _ in
//                                                CustomAdminRequestCardSkeleton()
//                                            }
//                                        } else if (adminPermissionViewModel.adminPermissionListResponse.isEmpty){
//                                            EmptyCard()
//                                                .frame(height: geo.size.height)
//                                                .listRowSeparator(.hidden)
//                                                .listRowBackground(Color.clear)
//                                        }
//                                        ForEach(adminPermissionViewModel.adminPermissionListResponse, id: \.permissionID){ item in
//                                            NavigationLink(
//                                                destination: PermissionDetailView(role: UserRoles.admin, permissionId: item.permissionID, adminPermissionViewModel: adminPermissionViewModel)
//                                            ){
//                                                CustomAdminRequestCard( name: item.appUser.fullName, title: item.categoryType?.toReadableTitle() ?? "", decs: item.reason ?? "", imageProfile: item.appUser.userInfo.imageURL ?? "", time: item.requestTime.toAMPM(), date: item.requestDate, role: item.appUser.userInfo.role, status: .constant(item.status), permissionID: item.permissionID , adminPermissionViewModel: adminPermissionViewModel,
//                                                isChangeStatus: $isChangeStatus)
//                                            }
//                                            
//                                            .onAppear{
//                                                if adminPermissionViewModel.shouldLoadMorePermission(currentItem: item){
//                                                    adminPermissionViewModel.loadMorePermissionRequest(roleType: (adminPermissionViewModel.selectedRole?.rawValue.uppercased() ?? ""), requestDate: adminPermissionViewModel.selectedStartDate?.toYMD() ?? "", statusType: adminPermissionViewModel.selectedStatusType?.rawValue ?? "" , categoryType: adminPermissionViewModel.selectedCategoryType)
//                                                }
//                                            }
//                                        }
//                                        if adminPermissionViewModel.isLoadingMore{
//                                            ForEach(0..<2, id: \.self) { _ in
//                                                CustomAdminRequestCardSkeleton()
//                                            }
//                                            
//                                        }
//                                        
//                                    }
           
                                    
                                    if(tabname == "overtime"){
                                        let approvedOvertimes = adminOTViewModel.overtimeResponseList
                                            .filter {
                                            $0.totalStudentOvertimes >= 4 && $0.isApproved == true
                                        }
                                        let unapprovedStaffOvertimes = adminOTViewModel.overtimeStaffResponseList.filter {
                                            $0.isApproved == false
                                        }
                                        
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
                            adminPermissionViewModel.selectedRole = nil
                            adminPermissionViewModel.selectedStartDate = nil
                            adminPermissionViewModel.selectedStatusType = nil
                            adminPermissionViewModel.selectedCategoryType = ""
                            
                            adminLeaveViewModel.selectedRole = nil
                            adminLeaveViewModel.selectedStartDate = nil
                            adminLeaveViewModel.selectedEndDate = nil
                            adminLeaveViewModel.selectedClassId = ""
                            adminLeaveViewModel.selectedShiftType = nil
                            
                            adminOTViewModel.getAllOTRequest()
                            adminOTViewModel.getAllStaffOTRequest(
                                date: Date().toRequestDateStringFormat()
                            )
                            adminLeaveViewModel.getAllRequestLeave(roleType: "", startDate: "", endDate: "",classId: nil , shiftType: "")
                            adminPermissionViewModel.getRequestPermission(roleType: "", requestDate: "", statusType: "", categoryType: "")
                        }
                        .id(tabname)
                        .sheet(isPresented: $isPresented){
                            ZStack{
                                Color.whi.ignoresSafeArea()
                                if(tabname == "permission"){
                                    PermissionButtonSheet(permissionViewModel: adminPermissionViewModel, geometry: geo)
                                        .presentationDetents([.height(500)])
                                        .presentationDragIndicator(.visible)
                                }
                                if(tabname == "leave"){
                                    LeaveRequestButtonSheet(adminLeaveViewModel: adminLeaveViewModel, geometry: geo)
                                        .presentationDetents([.height(500)])
                                        .presentationDragIndicator(.visible)
                                }
                                if(tabname == "overtime"){
                                    OvertimeButtonSheet(overtimeViewModel: adminOTViewModel, geometry: geo )
                                        .presentationDetents([.medium])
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
            .onChange(of: adminOTViewModel.isUpdateStatusSuccess) { oldValue, newValue in
                if newValue {
                    adminOTViewModel.getAllStaffOTRequest(
                        date: Date().toRequestDateStringFormat()
                    )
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
                if tabname == "permission" {
                    adminPermissionViewModel.getRequestPermission(roleType: "", requestDate: "", statusType: "", categoryType: "")
                }
                if tabname == "leave" {
                    adminLeaveViewModel.getAllRequestLeave(roleType: selectedRole ?? "".uppercased(), startDate: selectedStartDate?.toRequestDateString(), endDate: selectedEndDate?.toRequestDateString(),classId: nil , shiftType: selectedShiftType?.rawValue.uppercased())
                }
                if tabname == "overtime" {
                    adminOTViewModel.getAllOTRequest()
                    adminOTViewModel.getAllStaffOTRequest(
                        date: Date().toRequestDateStringFormat()
                    )
                }
            }
            .onAppear{
                // if start appear from tap overtime
                if tabname == "leave" && adminLeaveViewModel.adminLeaveRequestListResponse.isEmpty {
                    adminLeaveViewModel.getAllRequestLeave(roleType: selectedRole ?? "".uppercased(), startDate: selectedStartDate?.toRequestDateString(), endDate: selectedEndDate?.toRequestDateString(),classId: nil , shiftType: selectedShiftType?.rawValue.uppercased())
                }else if tabname == "overtime"{
                    adminOTViewModel.getAllOTRequest()
                    adminOTViewModel.getAllStaffOTRequest(
                        date: Date().toRequestDateStringFormat()
                    )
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

