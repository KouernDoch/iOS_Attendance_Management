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
    @State private var statuses: [Status] = [.approved, .rejected, .approved, .pending, .approved, .rejected, .approved, .pending]
    var role: String? = "staff"
    @State private var userRoles: UserRoles = .student
    @StateObject private var permissionViewModel: PermissionViewModel = PermissionViewModel()
    let columns = [
        GridItem(.flexible())
    ]
    var body: some View {
        GeometryReader { geo in
            NavigationStack {
                ZStack {
                    Color(colorScheme == .light ? Color.background : Color.clear)
                        .ignoresSafeArea(.all)
                    
                    VStack(spacing: 35){
                        VStack {
                            HeaderComponentView(userRoles: $userRoles, geometry: geo)
                            DateSelect { selectedMonth in
                                print("Filtering by month: \(selectedMonth)")
                            }
                        }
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
                                        ForEach(statuses.indices, id: \.self){ index in
                                            NavigationLink(
                                                destination: PermissionDetailRequestView(role: userRoles, permissionViewModel: permissionViewModel)
                                            ){
                                                CustomRequestCard(title: "Permission Request", status: $statuses[index])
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
        }
    }
}


#Preview {
    //ContentView()
    StaffRequestView()
        .environmentObject(LanguageManager.shared)
}
