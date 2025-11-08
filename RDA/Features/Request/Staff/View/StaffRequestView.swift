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
    var role: String? = "staff"
    @State private var userRoles: UserRoles = .student
    @StateObject private var permissionViewModel: PermissionViewModel = PermissionViewModel()
//    @StateObject private var mockDataViewModel: MockDataViewModel = MockDataViewModel()
//    @EnvironmentObject var mockDataViewModel: MockDataViewModel
    private var mockDataViewModel = MockDataViewModel.shared
    let columns = [
        GridItem(.flexible())
    ]
    @State private var refreshID = UUID()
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
                                    print("Filtering by month: \(selectedMonth)")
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
                                        ForEach(/*permissionViewModel.permissionResponseList*/
                                            mockDataViewModel.leaveList, id: \.permissionID){ item in
                                            NavigationLink(
                                                destination: LeaveDetailRequestView(role: userRoles, status: item.status, permissionId: item.permissionID, /*permissionViewModel: permissionViewModel*/ mockDataViewModel: mockDataViewModel)
                                            ){
                                                CustomRequestCard(title: item.categoryType,desc: item.reason,date: item.requestDate,time: item.requestTime ?? "2-houre", status: .constant(item.status))
                                            }
                                        }
                                    }
                                    
//                                    if(tabname == "Permission"){
//                                        ForEach(/*permissionViewModel.permissionResponseList*/
//                                            mockDataViewModel.permissionList, id: \.permissionID){ item in
//                                            NavigationLink(
//                                                destination: PermissionDetailRequestView(role: userRoles, status: item.status, permissionId: item.permissionID, /*permissionViewModel: permissionViewModel*/mockDataViewModel: mockDataViewModel)
//                                            ){
//                                                CustomRequestCard(title: item.categoryType,desc: item.reason,date: item.requestDate,time: item.leaveTime ?? "2-houre", status: .constant(item.status))
//                                            }
//                                        }
//                                    }
                                    if tabname == "Overtime" {
                                        ForEach(mockDataViewModel.overtimeList, id: \.overtimeID) { item in
                                            NavigationLink(
                                                destination: OvertimeDetailRequestView(role: userRoles, overtimeId: item.overtimeID, mockDataViewModel: mockDataViewModel)
                                            ) {
                                                CustomRequestCard(
                                                    title: "Overtime",
                                                    desc: item.objective,
                                                    date: item.requestTime,
                                                    time: item.duration, 
                                                    status: .constant(item.status)
                                                )
                                            }
                                        }
                                    }

                                }
                                .padding(.vertical)
                                .id(tabname)
                                .id(refreshID)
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
                            PopupButton(
                                isPopup: $isPopup,
                                showOvertimeRequest: $showOvertimeRequest,
                                showLeaveRequest: $showLeaveRequest,
                                showPermissionRequest: $showPermissionRequest,
                                role: role ?? "staff", permissionViewModel: permissionViewModel
                            )
                            .offset(y: 35)
                        }
                    }
                }
            }
            .onReceive(mockDataViewModel.$leaveList){ newLeaveList in
                refreshID = UUID()
            }
            .onReceive(mockDataViewModel.$permissionList){ newLeaveList in
                refreshID = UUID()
            }
            .onReceive(mockDataViewModel.$overtimeList){ newLeaveList in
                refreshID = UUID()
            }
            .onAppear {
                //permissionViewModel.getRequestPermission()
//                mockDataViewModel.getPermissionData()
//                mockDataViewModel.getLeaveData()
//                mockDataViewModel.getAllOvertime()
            }
        }
    }
}


#Preview {
    //ContentView()
    StaffRequestView()
        .environmentObject(LanguageManager.shared)
        .environmentObject(MockDataViewModel.shared)
    
}
