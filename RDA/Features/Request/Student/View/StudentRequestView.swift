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
    var role: UserRoles = .student
    @State private var userRoles: UserRoles = .student
    let columns = [
        GridItem(.flexible())
    ]
    @StateObject var permissionViewModel : PermissionViewModel = PermissionViewModel()
    
    @StateObject var leaveViewModel: LeaveRequestViewModel = LeaveRequestViewModel()
//    @EnvironmentObject var mockDataViewModel: MockDataViewModel
    private var mockDataViewModel = MockDataViewModel.shared
    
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
                                        if leaveViewModel.leaveRequestListResponse.isEmpty {
//                                            Image()
                                            Text("You don't have any leave request")
                                                .foregroundStyle(.primary)
                                        }
                                        ForEach(leaveViewModel.leaveRequestListResponse, id: \.leaveID){ item in
                                
                                            NavigationLink(
                                                destination: LeaveDetailRequestView(role: userRoles, status: item.statusType, leaveId: item.leaveID, leaveViewModel: leaveViewModel)
                                            ){
                                                CustomRequestCard(title: "Leave Request",desc: item.reason,date: item.startedDate,time: dateDifferenceInDays(start: item.startedDate, end: item.endedDate), status: .constant(item.statusType))
                                            }
                                        }
                                    }
                                    
                                    if(tabname == "Permission"){
                                        if permissionViewModel.permissionResponseList.isEmpty {
//                                            Image()
                                            Text("You don't have any permission request")
                                                .foregroundStyle(.primary)
                                        }
                                        ForEach(permissionViewModel.permissionResponseList, id: \.permissionID){ item in
                                            NavigationLink(
                                                destination: PermissionDetailRequestView(role: userRoles, status: item.status, permissionId: item.permissionID, permissionViewModel: permissionViewModel)
                                            ){
                                                CustomRequestCard(title: item.categoryType,desc: item.reason,date: item.requestDate,time: item.requestTime ?? "2-hour", status: .constant(item.status))
                                            }
                                        }
                                    }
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
                                role: role, permissionViewModel: permissionViewModel,
                                leaveViewModel: leaveViewModel
                            )
                            .offset(y: 35)
                        }
                    }
                }
            }
            .onReceive(permissionViewModel.$permissionResponseList){ newLeaveList in
                //permissionViewModel.getRequestPermission()
            }
            .onReceive(leaveViewModel.$leaveRequestListResponse){ newLeaveList in
                //leaveViewModel.getAllLeaveRequest()
            }
            .onChange(of: leaveViewModel.isPostSuccess) {
                if leaveViewModel.isPostSuccess {
                    leaveViewModel.getAllLeaveRequest()
                    leaveViewModel.isPostSuccess = false
                }
            }
            
            .onAppear {
                permissionViewModel.getRequestPermission()
                leaveViewModel.getAllLeaveRequest()
            }
        }
    }
}


#Preview {
    //ContentView()
    StudentRequestView()
        .environmentObject(LanguageManager.shared)
        //.environmentObject(MockDataViewModel.shared)
//        .preferredColorScheme(.dark)
}
