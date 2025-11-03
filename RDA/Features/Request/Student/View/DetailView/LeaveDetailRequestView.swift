//
//  LeaveDetailRequestView.swift
//  RDA
//
//  Created by Eang Kimlong on 10/16/25.
//

import SwiftUI

struct LeaveDetailRequestView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) private var dismiss
    
    var requestDetailType = "Overtime"
    var reasonType: String = "Reason For Leave"
    var role: UserRoles
    
    @State private var showPicker = false
    @State private var isEdit = false
    @State private var isDelete = false
    
    @State private var isRotated = false
    @State private var category : String = ""
    @State private var showPopup = false
    @State private var showStartDatePicker = false
    @State private var showEndDatePicker = false
    @State private var selectedStartDate = Date()
    @State private var selectedEndDate = Date()
    @State private var showStartTimePicker = false
    @State private var showEndTimePicker = false
    @State private var selectedStartTime = Date()
    @State private var selectedEndTime = Date()
    @State private var isTicked = false
    @State private var shiftType: ShiftType = .defaultValue
    @State private var briefReason : String = ""
    @State private var isStartTimeSelected: Bool = false
    @State private var isEndTimeSelected: Bool = false
    var status: Status = .pending
    
    var duration: String {
        let calendar = Calendar.current
        let daysBetween = calendar.dateComponents([.day], from: selectedStartDate, to: selectedEndDate).day ?? 0
        
        if daysBetween == 0 {
            return "0 day"
        } else if daysBetween == 1 {
            return "\(daysBetween) day"
        } else if daysBetween > 1 {
            return "\(daysBetween) days"
        } else {
            return ""
        }
    }
    
    var permissionId: String = ""
    //@ObservedObject var permissionViewModel: PermissionViewModel
    @ObservedObject var mockDataViewModel: MockDataViewModel
    var body: some View {
        GeometryReader { geometry in
            ScrollView(showsIndicators: false){
                VStack(spacing: 20) {
                    VStack(spacing: 18) {
                        CustomToolBarProfile(geometry: geometry, fullname: mockDataViewModel.leaveDetail?.appUser.fullName ?? "", studentClass: mockDataViewModel.leaveDetail?.appUser.userInfo.university ?? "", status: mockDataViewModel.leaveDetail?.status ?? .pending)
                        Divider()
                        VStack(alignment:.leading, spacing: 20){
                            Text(languageManager.localizedString(forKey: "Request Information"))
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                .foregroundStyle(.prime)
                                .bold()
                            if isEdit{
                                VStack(alignment: .leading){
                                    Text(languageManager.localizedString(forKey: "Category"))
                                        .foregroundStyle(.blac)
                                    CategorySelectionPopup(selectedCategory: $category, geometry: geometry, typeRequest: "Leave Request")
                                }
                                HStack{
                                    VStack{
                                        CalendaLabel( label: "Date", selectedDate: $selectedStartDate, showDatePicker: $showStartDatePicker)
                                    }
                                    .popover(isPresented: $showStartDatePicker, attachmentAnchor: .point(.bottomTrailing)) {
                                        VStack{
                                            DatePickerPopup(
                                                isPresented: $showStartDatePicker,
                                                selectedDate: $selectedStartDate
                                            )
                                        }
                                        .frame(minWidth: 300)
                                        .presentationCompactAdaptation(.popover)
                                    }
                                    VStack{
                                        TimePickerLabel(labelName: "Time", selectedCheckInTime: $selectedStartTime, isSelectedTime: $isStartTimeSelected, showTimePicker: $showStartTimePicker)
                                    }
                                    .popover(isPresented: $showStartTimePicker, attachmentAnchor: .point(.bottomTrailing)) {
                                        VStack{
                                            TimePickerPopup(
                                                isPresented: $showStartTimePicker,
                                                selectedTime: $selectedStartTime,
                                                isSelectedTime: $isStartTimeSelected
                                            )
                                        }
                                        .frame(minWidth: 300)
                                        .presentationCompactAdaptation(.popover)
                                    }
                                }
                            } else {
                                HStack{
                                    DateView(label: "Date", selectedDate: mockDataViewModel.leaveDetail?.requestDate ?? "")
                                    DateView(label: "Time", selectedDate: mockDataViewModel.leaveDetail?.requestTime ?? "", iconUrl: "clock.arrow.circlepath")
                                }
                            }
                            
                            
//                            DurationLabel(duration: "Leave Early", isViewOnly: true, labelName: "Request Type", iconUrl: "circle.grid.2x2")
                            HStack{
                                if isEdit {
                                    VStack(alignment: .leading){
                                        Text(languageManager.localizedString(forKey: "Shift"))
                                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                        HStack(spacing: 70) {
                                            TickLabelView(shiftType: $shiftType, label: ShiftType.morning)
                                            TickLabelView(shiftType: $shiftType, label: ShiftType.afternoon)
                                            
                                        }
                                    }
                                } else {
                                    DurationLabel(duration: isEdit ? duration : "2 days", isViewOnly: true)
                                    FieldView(labelName: "Shift", text: "Morning")
                                }
                            }
                            HStack{
                                if isEdit{
                                    TextEditField(label: reasonType, briefReasonPlaceholder: mockDataViewModel.leaveDetail?.reason ?? "", briefReason: $briefReason, isViewOnly: false, height: 180)
                                } else {
                                    TextEditField(label: reasonType, briefReasonPlaceholder: mockDataViewModel.leaveDetail?.reason ?? "", briefReason: .constant(""), isViewOnly: true, height: 180)
                                }
                            }
                            if isEdit{
                                HStack{
                                    CustomSubmitRequestButton(iconUrl: "paperplane.fill", title: "Submit Request", /*isFormValid: isFormatValid()*/){
                                        let user = AppUser(
                                            userID: mockDataViewModel.leaveDetail?.appUser.userID ?? "",
                                            fullName: mockDataViewModel.leaveDetail?.appUser.fullName ?? "",
                                            email: mockDataViewModel.leaveDetail?.appUser.email ?? "",
                                            userInfo: UserInfor(role: "Student", imageURL: "", university: "RUPP"),
                                            createdAt: "2025-10-01T09:00:00Z",
                                            updatedAt: "2025-10-30T09:00:00Z"
                                        )
                                        
                                        let adminResponse = AdminResponseDTO(responseDialog: "Approved by Admin ")
                                        
                                        let newItem = Item(
                                            permissionID: permissionId,
                                            appUser: user,
                                            categoryType: category,
                                            requestDate: selectedStartDate.formatted(.dateTime.month(.abbreviated).day().year()),
                                            leaveTime: selectedStartTime.formatted(.dateTime.hour().minute()) ,
                                            shift: shiftType.rawValue,
                                            reason: briefReason,
                                            status: .pending,
                                            createdAt: "2025-10-01T09:00:00Z",
                                            updatedAt: "2025-10-30T09:00:00Z",
                                            adminResponseDTO: adminResponse
                                        )
                                        mockDataViewModel.updateLeave(by: permissionId, with: newItem)
                                        mockDataViewModel.refreshAllLists()
                                        dismiss()
                                    }
                                }
                            }
                        }
                        .padding()
                        .padding(.top,20)
                        .background(.whi)
                        .cornerRadius(15)
                        
                        Spacer()
                    }
                    .padding()
                }
                .navigationBarTitleDisplayMode(.inline)
                .navigationBarBackButtonHidden(true)
                .toolbarBackground(.clear, for: .navigationBar)
                .toolbarBackground(.visible, for: .navigationBar)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button(action: {
                            dismiss()
                        }) {
                            Image(systemName: "chevron.backward")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(.black)
                                .padding(8)
                                .background(Color.clear)
                        }
                    }
                    
                    ToolbarItem(placement: .principal) {
                        Text("Leave Detail")
                            .font(.headline)
                            .foregroundStyle(.black)
                    }
                    
                    if(status == .pending){
                        ToolbarItem(placement: .navigationBarTrailing) {
                            VStack{
                                Button(action: {
                                    showPicker.toggle()
                                }) {
                                    Image(systemName: "ellipsis")
                                        .font(.system(size: 18))
                                        .foregroundStyle(.black)
                                        .padding(8)
                                        .background(.clear)
                                        .rotationEffect(Angle.degrees(90))
                                        .background(Color.clear)
                                }
                            }
                            .popover(isPresented: $showPicker, attachmentAnchor: .point(.bottom)) {
                                VStack(spacing: 15) {
                                    Button(action:{
                                        isEdit.toggle()
                                        isDelete = false
                                        showPicker = false
                                    }){
                                        HStack{
                                            Image(systemName: "pencil.and.list.clipboard")
                                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                                .foregroundStyle(.prime)
                                            Text(languageManager.localizedString(forKey: "Edit"))
                                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                                .foregroundStyle(.blac)
                                            Spacer()
                                        }
                                    }
                                    Button(action:{
                                        mockDataViewModel.deleteLeave(by: permissionId)
                                        isEdit = false
                                        isDelete = true
                                        showPicker = false
                                        mockDataViewModel.refreshAllLists()
                                        dismiss()
                                    }){
                                        HStack{
                                            Image(systemName: "trash")
                                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                                .foregroundStyle(.error)
                                            Text(languageManager.localizedString(forKey: "Delete"))
                                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                                .foregroundStyle(.blac)
                                            Spacer()
                                        }
                                    }
                                }
                                .padding(.leading, 20)
                                .padding()
                                .frame(minWidth: 180)
                                .presentationCompactAdaptation(.popover)
                            }
                        }
                    }
                    
                }
            }
            .onTapGesture {
                hideKeyboard()
            }
            .onAppear{
                mockDataViewModel.getLeaveById(permissionId)
            }
        }
    }
}

#Preview {
    NavigationStack{
        LeaveDetailRequestView(role: UserRoles.student, mockDataViewModel: MockDataViewModel())
            .environmentObject(LanguageManager.shared)
            //.preferredColorScheme(.dark)
    }
}
