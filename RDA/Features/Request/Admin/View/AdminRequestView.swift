//
//  AdminRequestView.swift
//  RDA
//
//  Created by Eang Kimlong on 10/20/25.
//

import SwiftUI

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
    @State private var statuses: [Status] = [.approved, .rejected, .approved, .pending, .approved, .rejected, .approved, .pending]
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
                                        ForEach(statuses.indices, id: \.self){ index in
                                            NavigationLink(
                                                destination: LeaveDetailView(requestDetailType: "Leave Request" ,role: UserRoles.admin)
                                            ){
                                                CustomAdminRequestCard(title: "Leave Request", status: $statuses[index] )
                                            }
                                        }
                                    }
                                    if(tabname == "Permission"){
                                        ForEach(statuses.indices, id: \.self){ index in
                                            NavigationLink(
                                                destination: PermissionDetailView(role: UserRoles.admin)
                                            ){
                                                CustomAdminRequestCard(title: "Leave Early", status: $statuses[index])
                                            }
                                        }
                                    }
                                    if(tabname == "Overtime"){
                                        ForEach(statuses.indices, id: \.self){ index in
                                            NavigationLink(
                                                destination: OvertimeDetailView(role: userRoles)
                                            ){
                                                CustomOvertimeCard(status: $statuses[index])
                                            }
                                        }
                                    }
                                }
                                .padding(.vertical)
                            }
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
                                    OvertimeButtonSheet(geometry: geo)
                                        .presentationDetents([.medium, .large])
                                        .presentationDragIndicator(.visible)
                                }
                            }
                        }
                    }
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

