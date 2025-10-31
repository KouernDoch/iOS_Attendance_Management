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
    
    let listPermission: [Item] = (1...10).map { i in
        let user = AppUser(
            userID: UUID().uuidString,
            fullName: "User \(i)",
            email: "user\(i)@example.com",
            userInfo: UserInfor(role: "Student", imageURL: "", university: "RUPP"),
            createdAt: "2025-10-01T09:00:00Z",
            updatedAt: "2025-10-30T09:00:00Z"
        )
        
        let adminResponse = i % 2 == 0 ? AdminResponseDTO(responseDialog: "Approved by Admin \(i)") : nil
        
        return Item(
            permissionID: UUID().uuidString,
            appUser: user,
            categoryType: ["Leave Early", "LATE", "Go Outside"].randomElement()!,
            requestDate: "2025-10-\(String(format: "%02d", i))",
            leaveTime: i % 2 == 0 ? "14:00" : nil,
            shift: ["MORNING", "AFTERNOON", "NIGHT"].randomElement()!,
            reason: "Reason \(i) — Personal or urgent matter.",
            status: [Status.pending, .approved, .rejected].randomElement()!,
            createdAt: "2025-10-01T09:00:00Z",
            updatedAt: "2025-10-30T09:00:00Z",
            adminResponseDTO: adminResponse
        )
    }
    
    let leave: [Item] = (1...10).map { i in
        let user = AppUser(
            userID: UUID().uuidString,
            fullName: "User \(i)",
            email: "user\(i)@example.com",
            userInfo: UserInfor(role: "Student", imageURL: "", university: "RUPP"),
            createdAt: "2025-10-01T09:00:00Z",
            updatedAt: "2025-10-30T09:00:00Z"
        )
        
        let adminResponse = i % 2 == 0 ? AdminResponseDTO(responseDialog: "Approved by Admin \(i)") : nil
        
        return Item(
            permissionID: UUID().uuidString,
            appUser: user,
            categoryType: ["Special Leave", "Annual Leave", "Sick Leave"].randomElement()!,
            requestDate: "2025-10-\(String(format: "%02d", i))",
            leaveTime: i % 2 == 0 ? "14:00" : nil,
            shift: ["MORNING", "AFTERNOON", "NIGHT"].randomElement()!,
            reason: "Reason \(i) — Personal or urgent matter.",
            status: [Status.pending, .approved, .rejected].randomElement()!,
            createdAt: "2025-10-01T09:00:00Z",
            updatedAt: "2025-10-30T09:00:00Z",
            adminResponseDTO: adminResponse
        )
    }
    
    let overtimelist: [PayloadItem] = (1...10).map { i in
        let startHour = Int.random(in: 17...19)
        let endHour = startHour + Int.random(in: 1...3)
        
        let startedTime = EdTime(hour: startHour, minute: 0, second: 0, nano: 0)
        let endedTime = EdTime(hour: endHour, minute: 0, second: 0, nano: 0)
        
        let user = CurrentUserInfo(
            userID: UUID().uuidString,
            fullName: "Employee \(i)",
            email: "employee\(i)@company.com",
            userInfo: UserInfoOvertime(
                additionalProp1: AdditionalProp(),
                additionalProp2: AdditionalProp(),
                additionalProp3: AdditionalProp()
            ),
            createdAt: "2025-10-01T09:00:00Z",
            updatedAt: "2025-10-30T09:00:00Z"
        )
        
        return PayloadItem(
            overtimeID: UUID().uuidString,
            requestTime: "2025-10-\(String(format: "%02d", i))T08:00:00Z",
            startedTime: startedTime,
            endedTime: endedTime,
            objective: "Finish project module \(i)",
            duration: "\(endHour - startHour) hours",
            status: ["PENDING", "APPROVED", "REJECTED"].randomElement()!,
            isWeekDay: Bool.random(),
            rejectionReason: i % 3 == 0 ? "Overtime not required on this day" : "",
            currentUser: user,
            createdAt: "2025-10-01T09:00:00Z",
            updatedAt: "2025-10-30T09:00:00Z"
        )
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
                                        ForEach(/*permissionViewModel.permissionResponseList*/
                                            leave, id: \.permissionID){ item in
                                            NavigationLink(
                                                destination: PermissionDetailRequestView(role: userRoles, status: item.status, permissionId: item.permissionID, permissionViewModel: permissionViewModel)
                                            ){
                                                CustomRequestCard(title: item.categoryType,desc: item.reason,date: item.requestDate,time: item.leaveTime ?? "2-houre", status: .constant(item.status))
                                            }
                                        }
                                    }
                                    
                                    if(tabname == "Permission"){
                                        ForEach(/*permissionViewModel.permissionResponseList*/
                                            listPermission, id: \.permissionID){ item in
                                            NavigationLink(
                                                destination: PermissionDetailRequestView(role: userRoles, status: item.status, permissionId: item.permissionID, permissionViewModel: permissionViewModel)
                                            ){
                                                CustomRequestCard(title: item.categoryType,desc: item.reason,date: item.requestDate,time: item.leaveTime ?? "2-houre", status: .constant(item.status))
                                            }
                                        }
                                    }
                                    if tabname == "Overtime" {
                                        ForEach(overtimelist, id: \.overtimeID) { item in
                                            NavigationLink(
                                                destination: OvertimeDetailRequestView(role: userRoles)
                                            ) {
                                                CustomRequestCard(
                                                    title: "Overtime",
                                                    desc: item.objective,
                                                    date: item.requestTime,
                                                    time: item.duration, // remove quotes!
                                                    status: .constant(Status(rawValue: item.status) ?? .pending)
                                                )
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
