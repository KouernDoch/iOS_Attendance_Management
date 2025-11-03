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
    @State private var selectedStatus : String = ""
    @State private var selectedDateType : String = ""
    

//    var overtimeList: [AdminOvertimeItem] {
//        let formatter = DateFormatter()
//        formatter.dateFormat = "dd MMM, yyyy" // Use correct format (check your mock data carefully)
//
//        return adminMockViewModel.overtimeList.filter { item in
//            var matchesDate = true
//            var matchesStatus = true
//            var matchesDateType = true
//
//            
//            if let selectedDate = selectedDate,
//               let itemDate = formatter.date(from: item.startedTime) {
//                matchesDate = Calendar.current.isDate(itemDate, inSameDayAs: selectedDate)
//            }
//
//            
//            if !selectedStatus.isEmpty {
//                matchesStatus = item.status.rawValue == selectedStatus
//            }
//
//            
//            if !selectedDateType.isEmpty {
//                // Suppose you want to filter by weekday/weekend type:
//                if selectedDateType == "Weekday" {
//                    matchesDateType = item.isWeekDay == true
//                } else if selectedDateType == "Weekend" {
//                    matchesDateType = item.isWeekDay == false
//                }
//            }
//
//            return matchesDate && matchesStatus && matchesDateType
//        }
//    }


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
                                    if(tabname == "Leave"){
                                        ForEach(mockDataViewModel.leaveList, id:\.permissionID){ item in
                                            NavigationLink(
                                                destination: LeaveDetailView(requestDetailType: "Leave Request" ,role: UserRoles.admin, permissionId: item.permissionID, mockLeaveDetailData: mockDataViewModel)
                                            ){
                                                CustomAdminRequestCard(
                                                    name: item.appUser.fullName,
                                                    title: item.categoryType,
                                                    decs: item.reason, imageProfile: "student1",
                                                    time: item.leaveTime ?? "",
                                                    date: item.requestDate,
                                                    status: Binding(
                                                    get: { item.status },
                                                    set: { newStatus in
                                                        if let index = mockDataViewModel.leaveList.firstIndex(where: { $0.permissionID == item.permissionID }) {
                                                            mockDataViewModel.leaveList[index].status = newStatus
                                                        }
                                                    }),
                                                    leaveID: item.permissionID , mockDataViewModel: mockDataViewModel, isChangeStatus: $isChangeStatus)
                                            }
                                        }
                                    }
                                    if(tabname == "Permission"){
                                        ForEach(mockDataViewModel.permissionList, id: \.permissionID){ item in
                                            NavigationLink(
                                                destination: PermissionDetailView(role: UserRoles.admin, permissionId: item.permissionID, mockPermissionDetailData: mockDataViewModel)
                                            ){
                                                CustomAdminRequestCard( name: item.appUser.fullName, title: item.categoryType, decs: item.reason, imageProfile: "student2", time: item.leaveTime ?? "", date: item.requestDate, status: .constant(item.status), permissionID: item.permissionID , mockDataViewModel: mockDataViewModel,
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
                                    PermissionButtonSheet(geometry: geo)
                                        .presentationDetents([.height(500)])
                                        .presentationDragIndicator(.visible)
                                }
                                if(tabname == "Overtime"){
                                    OvertimeButtonSheet(selectFilterDateLeft: $selectedDate, selectedStatus: $selectedStatus, selectedDateType: $selectedDateType, geometry: geo, )
                                        .presentationDetents([.medium, .large])
                                        .presentationDragIndicator(.visible)
                                }
                            }
                        }
                    }
                }
            }
            .onReceive(mockDataViewModel.$leaveList) { newLeaveList in
                refreshID = UUID()
            }
            .onReceive(mockDataViewModel.$permissionList) { newLeaveList in
                refreshID = UUID()
            }
            .onReceive(adminMockViewModel.$overtimeList) { newLeaveList in
                refreshID = UUID()
            }
            .onAppear{
//                mockDataViewModel.getPermissionData()
//                mockDataViewModel.getLeaveData()
//                adminMockViewModel.getData()
            }
        }
    }
}


#Preview {
    //ContentView()
    AdminRequestView ()
        .environmentObject(LanguageManager.shared)
}

