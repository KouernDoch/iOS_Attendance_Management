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
    var role: String? = "student"
    @State private var userRoles: UserRoles = .student
    var body: some View {
        GeometryReader { geo in
            NavigationStack {
                ZStack {
                    Color(colorScheme == .light ? Color.background : Color.clear)
                        .ignoresSafeArea(.all)
                    
                    VStack(spacing: 20) {
                        
                        HeaderComponentView(userRoles: $userRoles, geometry: geo)
                        
                        // Month Filter
                        VStack {
                            DateSelect { selectedMonth in
                                print("Filtering by month: \(selectedMonth)")
                            }
                        }
                        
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
                            LazyVStack(spacing: 16){ // Use LazyVStack for better performance
                                
//                                switch $tabname {
//                                case :
//                                    ForEach(0..<10){ _ in
//                                        NavigationLink(
//                                            destination: LeaveDetailRequestView(role: userRoles)
//                                        ){
//                                            CustomRequestCard()
//                                        }
//                                    }
//                                case "Permission":
//                                    ForEach(0..<10){ _ in
//                                        NavigationLink(
//                                            destination: LeaveDetailRequestView(role: userRoles)
//                                        ){
//                                            CustomRequestCard()
//                                        }
//                                    }
//                                case "Overtime":
//                                    ForEach(0..<10){ _ in
//                                        NavigationLink(
//                                            destination: LeaveDetailRequestView(role: userRoles)
//                                        ){
//                                            CustomRequestCard()
//                                        }
//                                    }
//                                }
                                if(tabname == "Leave"){
                                    ForEach(0..<10){ _ in
                                        NavigationLink(
                                            destination: LeaveDetailRequestView(role: userRoles)
                                        ){
                                            CustomRequestCard(title: "Leave Request", status: .approved)
                                        }
                                    }
                                }
                                if(tabname == "Permission"){
                                    ForEach(0..<10){ _ in
                                        NavigationLink(
                                            destination: PermissionDetailRequestView(role: userRoles)
                                        ){
                                            CustomRequestCard(title: "Permission Request", status: .pending)
                                        }
                                    }
                                }
                                if(tabname == "Overtime"){
                                    ForEach(0..<10){ _ in
                                        NavigationLink(
                                            destination: OvertimeDetailRequestView(role: userRoles)
                                        ){
                                            CustomRequestCard(title: "Overtime Request", status: .pending)
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding()
                    .overlay(alignment: .bottomTrailing){
                        PopupButton(
                            isPopup: $isPopup,
                            showOvertimeRequest: $showOvertimeRequest,
                            showLeaveRequest: $showLeaveRequest,
                            showPermissionRequest: $showPermissionRequest,
                            role: role ?? "staff"
                        )
                        .offset(y: 25)
                    }
                }
            }
        }
    }
}


#Preview {
    //ContentView()
    StudentRequestView()
        .environmentObject(LanguageManager.shared)
}
