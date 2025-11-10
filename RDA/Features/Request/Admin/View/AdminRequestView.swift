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
    //@StateObject var mockDataViewModel : MockDataViewModel  = MockDataViewModel()
    private var mockDataViewModel = MockDataViewModel.shared
//    @EnvironmentObject var mockDataViewModel : MockDataViewModel
    private var adminMockViewModel = AdminMockDataViewModel.shared
    
    @State private var selectedDate : Date?
    @State private var selectedStatus1 : String = ""
    @State private var filterRole : FilterRole = .student
    @State private var selectedStatus : Status = .approved
    @State private var selectedDateType : String = ""
    @State private var isApplyFilter : Bool = false
    @StateObject var adminPermissionViewModel: AdminPermissionViewModel = AdminPermissionViewModel()
    
    var body: some View {
        GeometryReader { geo in
            NavigationStack {
                ZStack {
                    Color(colorScheme == .light ? Color.background : Color.clear)
                        .ignoresSafeArea(.all)
                    
                    VStack(spacing: 35){
                        HeaderComponentView(userRoles: $userRoles, geometry: geo)
                        
                        
                        VStack(spacing: 20) {
                            HStack(spacing: 10){
                                ForEach(tabNames, id: \.self){ item in
                                    CustomTab(selectedTab: $tabname, tabName: item)
                                }
                            }
                            .padding(4)
                            .background(Color("Background"))
                            .cornerRadius(12)
                            .shadow(radius: 3)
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
                            ScrollView(.vertical, showsIndicators: false){
                                LazyVGrid(columns: columns, spacing: 16){
//                                    if(tabname == "Leave"){
//                                        ForEach(mockDataViewModel.leaveList, id:\.permissionID){ item in
//                                            NavigationLink(
//                                                destination: LeaveDetailView(requestDetailType: "Leave Request" ,role: UserRoles.admin, permissionId: item.permissionID, mockLeaveDetailData: mockDataViewModel)
//                                            ){
//                                                CustomAdminRequestCard(
//                                                    name: item.appUser.fullName,
//                                                    title: item.categoryType,
//                                                    decs: item.reason, imageProfile: "student1",
//                                                    time: item.requestTime ?? "",
//                                                    date: item.requestDate,
//                                                    status: Binding(
//                                                    get: { item.status },
//                                                    set: { newStatus in
//                                                        if let index = mockDataViewModel.leaveList.firstIndex(where: { $0.permissionID == item.permissionID }) {
//                                                            mockDataViewModel.leaveList[index].status = newStatus
//                                                        }
//                                                    }),
//                                                    leaveID: item.permissionID , mockDataViewModel: mockDataViewModel, isChangeStatus: $isChangeStatus)
//                                            }
//                                        }
//                                    }
                                    if(tabname == "Permission"){
                                        ForEach(adminPermissionViewModel.adminPermissionListResponse, id: \.permissionID){ item in
                                            NavigationLink(
                                                destination: PermissionDetailView(role: UserRoles.admin, permissionId: item.permissionID, adminPermissionViewModel: adminPermissionViewModel)
                                            ){
                                                CustomAdminRequestCard( name: item.appUser.fullName, title: item.categoryType, decs: item.reason, imageProfile: item.appUser.userInfo.imageURL, time: item.requestTime, date: item.requestDate, role: item.appUser.userInfo.role, status: .constant(item.status), permissionID: item.permissionID , adminPermissionViewModel: adminPermissionViewModel,
                                                isChangeStatus: $isChangeStatus)
                                            }
                                        }
                                        
                                    }
                                        
                                    
                                    if(tabname == "Overtime"){
                                        ForEach(adminMockViewModel.overtimeList, id: \.overtimeID){ item in
                                            NavigationLink(
                                                destination: OvertimeDetailView(role: userRoles,status: item.status, overtimeId: item.overtimeID, adminMockDataViewModel: adminMockViewModel)
                                            ){
                                                CustomOvertimeCard(name: item.instructorStandbys.compactMap { standby in
                                                    standby.instructor.name
                                                },startTime: item.startedTime,endTime: item.endedTime, date: item.requestTime, status: .constant(item.status), overtimeID: item.overtimeID, adminMockDataViewModel: adminMockViewModel)
                                            }
                                        }
                                    }
                                }
                                .padding(.vertical)
                            }
                            .id(refreshID)
                            .id(tabname)
                            .padding(.top, -10)
                        }
                        .padding(.horizontal)
                        .sheet(isPresented: $isPresented){
                            ZStack{
                                Color.whi.ignoresSafeArea()
                                if(tabname == "Permission" || tabname == "Leave"){
                                    
                                    PermissionButtonSheet(selectFilterDateLeft: $selectedDate, selectedStatus: $selectedStatus, selectFilterRole: $filterRole, geometry: geo, isApplyFilter : $isApplyFilter)
                                        .presentationDetents([.height(500)])
                                        .presentationDragIndicator(.visible)
                                }
                                if(tabname == "Overtime"){
                                    OvertimeButtonSheet(selectFilterDateLeft: $selectedDate, selectedStatus: $selectedStatus1, selectedDateType: $selectedDateType, geometry: geo, )
                                        .presentationDetents([.medium, .large])
                                        .presentationDragIndicator(.visible)
                                }
                            }
                        }
                    }
                }
            }
            .onReceive(adminPermissionViewModel.$adminPermissionListResponse) { newLeaveList in
                adminPermissionViewModel.getRequestPermission()
                //refreshID = UUID()
            }
//            .onChange(of: isApplyFilter) { newValue in
//                if newValue {
//                    adminPermissionViewModel.temporaryFilter(
//                        role: filterRole.rawValue,
//                        status: selectedStatus,
//                        date: selectedDate?.toRequestDateString() ?? ""
//                    )
//                }
//            }

//            .onReceive(mockDataViewModel.$permissionList) { newLeaveList in
//                refreshID = UUID()
//            }
//            .onReceive(adminMockViewModel.$overtimeList) { newLeaveList in
//                refreshID = UUID()
//            }
            .onAppear{
                adminPermissionViewModel.getRequestPermission()
            }
        }
    }
}


#Preview {
    //ContentView()
    AdminRequestView ()
        .environmentObject(LanguageManager.shared)
}

