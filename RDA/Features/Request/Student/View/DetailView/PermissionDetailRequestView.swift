//
//  PermissionDetailRequestView.swift
//  RDA
//
//  Created by Eang Kimlong on 10/21/25.
//

import SwiftUI

struct PermissionDetailRequestView : View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) private var dismiss
    
    var requestDetailType = "Overtime"
    var reasonType: String = "Reason"
    var role: UserRoles

    @State private var showPicker = false
    @State private var isEdit = false
    @State private var isDelete = false
    
    @State private var category : String = ""
    @State private var isRotated = false
    @State private var showPopup = false
    @State private var showTimePicker = false
    @State private var showDatePicker = false
    @State private var selectedDate = Date()
    @State private var showStartTimePicker = false
    @State private var showEndTimePicker = false
    @State private var selectedStartTime = Date()
    @State private var selectedEndTime = Date()
    @State private var isTicked = false
    @State private var shiftType: ShiftType = .defaultValue
    @State private var briefReason : String = ""
    @State private var isStartTimeSelected: Bool = false
    @State private var isEndTimeSelected: Bool = false
    @State private var showStartDatePicker = false
    @State private var showEndDatePicker = false
    @State private var selectedStartDate = Date()
    @State private var selectedEndDate = Date()
    var briefReasonPlaceholder = "eg., Dear teacher I would to ask for a short break"
    var timeLabel: String {
        switch category {
        case "":
            return "Time"
        case "Late Check-In":
            return "Check-in Time"
        case "Leave Early":
            return "Leave Time"
        case "Go outside":
            return "Arrived Time"
        default:
            return "00:00"
        }
    }
    
    
    var dateDuration: String {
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
    
    var duration: String {
        guard isStartTimeSelected && isEndTimeSelected else {
            return "--:--"
        }
        
        let calendar = Calendar.current
        let startComponents = calendar.dateComponents([.hour, .minute], from: selectedStartTime)
        let endComponents = calendar.dateComponents([.hour, .minute], from: selectedEndTime)
        
        guard let startHour = startComponents.hour,
              let startMinute = startComponents.minute,
              let endHour = endComponents.hour,
              let endMinute = endComponents.minute else {
            return "--:--"
        }
        
        let startTotalMinutes = startHour * 60 + startMinute
        let endTotalMinutes = endHour * 60 + endMinute
        
        var durationMinutes = endTotalMinutes - startTotalMinutes
        
        if durationMinutes < 0 {
            durationMinutes += 24 * 60
        }
        
        let hours = durationMinutes / 60
        let minutes = durationMinutes % 60
        
        return String(format: "%02d:%02d", hours, minutes)
    }
    
    var status : Status = .pending
    var permissionId: String = ""
    //@ObservedObject var permissionViewModel: PermissionViewModel
    @ObservedObject var mockDataViewModel: MockDataViewModel
    
    var body: some View {
        GeometryReader { geometry in
            ScrollView(showsIndicators: false){
                VStack(spacing: 20) {
                    VStack(spacing: 18) {
                        CustomToolBarProfile(geometry: geometry, fullname: mockDataViewModel.permissionDetail?.appUser.fullName ?? "", studentClass: mockDataViewModel.permissionDetail?.appUser.userInfo.university ?? "", status: mockDataViewModel.permissionDetail?.status ?? .pending)
                        Divider()
                        VStack(alignment:.leading, spacing: 20){
                            Text(languageManager.localizedString(forKey: "Request Information"))
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                .foregroundStyle(.prime)
                                .bold()
                            HStack{
                                if isEdit {
                                    VStack{
                                        CalendaLabel( label: "Date", selectedDate: $selectedEndDate, showDatePicker: $showEndDatePicker)
                                    }
                                    .popover(isPresented: $showEndDatePicker, attachmentAnchor: .point(.bottomLeading)) {
                                        VStack{
                                            DatePickerPopup(
                                                isPresented: $showEndDatePicker,
                                                selectedDate: $selectedEndDate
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
                                } else {
                                    DateView(label: "Date", selectedDate: mockDataViewModel.permissionDetail?.requestDate ?? " ", iconUrl: "calendar")
                                    DurationLabel(duration: "10 days", isViewOnly: true)
                                }
                            }
                            
                            HStack{
                                if isEdit {
                                    VStack(alignment: .leading){
                                        Text(languageManager.localizedString(forKey: "Shift"))
                                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                                        HStack(spacing: 70) {
                                            TickLabelView(shiftType: $shiftType, label: ShiftType.morning)
                                            TickLabelView(shiftType: $shiftType, label: ShiftType.afternoon)
                                            VStack{
                                                
                                            }
                                        }
                                        .frame(maxWidth: .infinity)
                                    }
                                } else {
                                    FieldView(labelName: "Shift", text: mockDataViewModel.permissionDetail?.shift ?? "")
                                    DateView(label: "Time", selectedDate: mockDataViewModel.permissionDetail?.requestTime ?? "", iconUrl: "clock.arrow.circlepath")
                                }
                            }
                            HStack{
                                if isEdit {
                                    
                                    VStack(alignment: .leading){
                                        Text(languageManager.localizedString(forKey: "request_type"))
                                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                                        CategorySelectionPopup(selectedCategory: $category, geometry: geometry, typeRequest: "Permission Request")
                                    }
                                } else {
                                    DurationLabel(duration: mockDataViewModel.permissionDetail?.categoryType ?? " ", isViewOnly: true, labelName: "Request Type", iconUrl: "circle.grid.2x2")
                                }
                            }
                            if isEdit {
                                TextEditField(label: reasonType, briefReasonPlaceholder: mockDataViewModel.permissionDetail?.reason ?? " ", briefReason: $briefReason, isViewOnly: false)
                            } else{
                                TextEditField(label: reasonType, briefReasonPlaceholder: mockDataViewModel.permissionDetail?.reason ?? "", briefReason: .constant(""), isViewOnly: true)
                            }
                            
                            if isEdit{
                                HStack{
                                    CustomSubmitRequestButton(iconUrl: "paperplane.fill", title: "Submit Request", /*isFormValid: isFormatValid()*/){
                                        let user = AppUser(
                                            userID: mockDataViewModel.permissionDetail?.appUser.userID ?? "",
                                            fullName: mockDataViewModel.permissionDetail?.appUser.fullName ?? "",
                                            email: mockDataViewModel.permissionDetail?.appUser.email ?? "",
                                            userInfo: UserInfor(role: "Student", imageURL: "", university: "RUPP"),
                                            createdAt: "2025-10-01T09:00:00Z",
                                            updatedAt: "2025-10-30T09:00:00Z"
                                        )
                                        
                                        let adminResponse = AdminResponseDTO(responseDialog: "Approved by Admin ")
                                        
                                        let newItem = Item(
                                            permissionID: permissionId,
                                            appUser: user,
                                            categoryType: category,
                                            requestDate: selectedDate.formatted(.dateTime.month(.abbreviated).day().year()),
                                            leaveTime: selectedStartTime.formatted(.dateTime.hour().minute()) ,
                                            shift: shiftType.rawValue,
                                            reason: briefReason,
                                            status: .pending,
                                            createdAt: "2025-10-01T09:00:00Z",
                                            updatedAt: "2025-10-30T09:00:00Z",
                                            adminResponseDTO: adminResponse
                                        )
                                        mockDataViewModel.updatePermission(by: permissionId, with: newItem)
                                        mockDataViewModel.refreshAllLists()
                                        dismiss()
                                    }
                                }
                            }
                        }
                        .padding()
                        .padding(.top, 20)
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
                        Text("Permission Detail")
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
                                        mockDataViewModel.deletePermission(by: permissionId)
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
//                permissionViewModel.getRequestPermissionByID(perimissionID: permissionId)
                mockDataViewModel.getPermissionById(permissionId)
            }
        }
    }
}

#Preview {
    NavigationStack{
        PermissionDetailRequestView(role: UserRoles.admin, /*permissionViewModel: PermissionViewModel()*/ mockDataViewModel: MockDataViewModel())
            .environmentObject(LanguageManager.shared)
    }
}
