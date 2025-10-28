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
    @State private var statuses: [Status] = [.approved, .rejected, .approved, .pending, .approved, .rejected, .approved, .pending]
    var role: String? = "student"
    @State private var userRoles: UserRoles = .student
    let columns = [
        GridItem(.flexible())
    ]
    @StateObject var permissionViewModel : PermissionViewModel = PermissionViewModel()
    var body: some View {
        GeometryReader { geo in
            NavigationStack {
                ZStack {
                    Color(colorScheme == .light ? Color.background : Color.clear)
                        .ignoresSafeArea(.all)
                    
                    VStack(spacing: 35){
                        HeaderComponentView(userRoles: $userRoles, geometry: geo)
                        
                        VStack {
                            DateSelect { selectedMonth in
                                print("Filtering by month: \(selectedMonth)")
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
                                        ForEach(statuses.indices, id: \.self) { index in
                                            NavigationLink(
                                                destination: LeaveDetailRequestView(role: userRoles)
                                            ) {
                                                CustomRequestCard(
                                                    title: "Leave Request",
                                                    status: $statuses[index]
                                                )
                                            }
                                        }
                                    }
                                    
                                    if(tabname == "Permission"){
                                        ForEach(permissionViewModel.permissionResponseList, id: \.permissionID){ item in
                                            NavigationLink(
                                                destination: PermissionDetailRequestView(role: userRoles, status: item.status, permissionId: item.permissionID, permissionViewModel: permissionViewModel)
                                            ){
                                                CustomRequestCard(title: item.categoryType, status: .constant(item.status))
                                            }
                                        }
                                    }
                                    if(tabname == "Overtime"){
                                        ForEach(statuses.indices, id: \.self){ index in
                                            NavigationLink(
                                                destination: OvertimeDetailRequestView(role: userRoles)
                                            ){
                                                CustomRequestCard(title: "Overtime Request",status: $statuses[index])
                                            }
                                        }
                                    }
                                }
                                .padding(.vertical)
                                .id(tabname)
                            }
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
                                role: role ?? "staff"
                            )
                            .offset(y: 35)
                        }
                    }
                }
            }
            .onAppear {
                permissionViewModel.getRequestPermission()
            }
        }
    }
}


#Preview {
    //ContentView()
    StudentRequestView()
        .environmentObject(LanguageManager.shared)
}
