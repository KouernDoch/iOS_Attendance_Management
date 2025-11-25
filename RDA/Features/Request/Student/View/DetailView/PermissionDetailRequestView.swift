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
    
    @State private var isRotated = false
    @State private var showPopup = false
    @State private var showTimePicker = false
    @State private var showDatePicker = false
    @State private var showStartTimePicker = false
    @State private var showEndTimePicker = false

    @State private var isTicked = false
   
    @State private var isStartTimeSelected: Bool = true
    @State private var isEndTimeSelected: Bool = false
    @State private var showStartDatePicker = false
    @State private var showEndDatePicker = false
   
    var briefReasonPlaceholder = "eg., Dear teacher I would to ask for a short break"
    var timeLabel: String {
        switch permissionViewModel.category {
        case "":
            return "Time"
        case "Late":
            return "Checked In Time"
        case "Leave Early":
            return "Leave Time"
        case "Go outside":
            return "Arrived Time"
        default:
            return "00:00"
        }
    }
    
    

    
    var status : Status = .pending
    var permissionId: String = ""
    @ObservedObject var permissionViewModel: PermissionViewModel
    @StateObject private var alert = NativeAlertManager.shared
    var isNotification: Bool = false
    var body: some View {
        GeometryReader { geometry in
            ScrollView(showsIndicators: false){
                VStack(spacing: 20) {
                    VStack(spacing: 18) {
                        CustomToolBarProfile(
                            geometry: geometry,
                            fullname: permissionViewModel.permissionDetail?.appUser?.fullName ?? "",
                            studentClass: permissionViewModel.permissionDetail?.appUser?.className ?? "PVH",
                            status: permissionViewModel.permissionDetail?.status ?? .pending, imageUrl: permissionViewModel.permissionDetail?.appUser?.userInfo.imageURL ?? "")
                        Divider()
                        VStack(alignment:.leading, spacing: 20){
                            Text(languageManager.localizedString(forKey: "Request Information"))
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                .foregroundStyle(.prime)
                                .bold()
                            HStack{
                                if isEdit {
                                    VStack{
                                        CalendaLabel( label: "Date", selectedDate: $permissionViewModel.selectedDate, showDatePicker: $showEndDatePicker, isDateSelected: true)
                                        if !permissionViewModel.isValidDate(permissionViewModel.selectedDate) {
                                            Text("Permission in Morning Must Be Today")
                                                .foregroundColor(.red)
                                                .font(.caption)
                                        }
                                    }
                                    .popover(isPresented: $showEndDatePicker, attachmentAnchor: .point(.bottomLeading)) {
                                        VStack{
                                            DatePickerPopup(
                                                isPresented: $showEndDatePicker,
                                                selectedDate: $permissionViewModel.selectedDate
                                            )
                                        }
                                        .frame(minWidth: 300)
                                        .presentationCompactAdaptation(.popover)
                                    }
                                    VStack{
                                        TimePickerLabel(labelName: "Time", selectedCheckInTime: $permissionViewModel.selectedCheckInTime, isSelectedTime: $isStartTimeSelected, showTimePicker: $showStartTimePicker)
                                        if permissionViewModel.shiftType == .morning &&
                                            !permissionViewModel.isValidTimeMorning(permissionViewModel.selectedCheckInTime) {
                                            Text("Permission in Morning Must Be 2 hours Before 12 PM")
                                                .foregroundColor(.red)
                                                .font(.caption)
                                        }
                                                        
                                        if permissionViewModel.shiftType == .afternoon &&
                                            !permissionViewModel.isValidTimeAfterNoon(permissionViewModel.selectedCheckInTime) {
                                            Text("Permission in Afternoon Must Be 2 hours Before 5 PM")
                                                .foregroundColor(.red)
                                                .font(.caption)
                                        }
                                    }
                                    .popover(isPresented: $showStartTimePicker, attachmentAnchor: .point(.bottomTrailing)) {
                                        VStack{
                                            TimePickerPopup(
                                                isPresented: $showStartTimePicker,
                                                selectedTime: $permissionViewModel.selectedCheckInTime,
                                                isSelectedTime: $isStartTimeSelected
                                            )
                                        }
                                        .frame(minWidth: 300)
                                        .presentationCompactAdaptation(.popover)
                                    }
                                    
                                } else {
                                    DateView(label: "Date", selectedDate: permissionViewModel.permissionDetail?.requestDate ?? " ", iconUrl: "calendar")
//                                    DurationLabel(duration: "10 days", isViewOnly: true)
                                    DateView(label: "Time", selectedDate: permissionViewModel.permissionDetail?.requestTime ?? "", iconUrl: "clock.arrow.circlepath")
                                }
                            }
                            DurationLabel(duration: permissionViewModel.permissionDetail?.categoryType ?? " ", isViewOnly: true, labelName: "Request Type", iconUrl: "circle.grid.2x2")
                            HStack{
                                if isEdit {
                                    VStack(alignment: .leading){
                                        Text(languageManager.localizedString(forKey: "Shift"))
                                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                                        HStack(spacing: 70) {
                                            TickLabelView(shiftType: $permissionViewModel.shiftType, label: ShiftType.morning)
                                            TickLabelView(shiftType: $permissionViewModel.shiftType, label: ShiftType.afternoon)
                                            VStack{
                                                
                                            }
                                        }
                                        .frame(maxWidth: .infinity)
                                    }
                                } else {
                                    FieldView(labelName: "Shift", text: (permissionViewModel.permissionDetail?.shift ?? .defaultValue).rawValue)
                                }
                            }
                            HStack{
                                if isEdit {
                                    
                                    VStack(alignment: .leading){
                                        Text(languageManager.localizedString(forKey: "request_type"))
                                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                                        CategorySelectionPopup(selectedCategory: $permissionViewModel.category, geometry: geometry, typeRequest: "Permission Request")
                                    }
                                } else {
//                                    DurationLabel(duration: permissionViewModel.permissionDetail?.categoryType ?? " ", isViewOnly: true, labelName: "Request Type", iconUrl: "circle.grid.2x2")
                                }
                            }
                            if isEdit {
                                TextEditField(label: reasonType, briefReasonPlaceholder: permissionViewModel.permissionDetail?.reason ?? " ", briefReason: $permissionViewModel.briefReason, isViewOnly: false)
                            } else{
                                TextEditField(label: reasonType, briefReasonPlaceholder: permissionViewModel.permissionDetail?.reason ?? "", briefReason: .constant(""), isViewOnly: true)
                            }
                            
                            if isEdit{
                                HStack{
                                    CustomSubmitRequestButton(iconUrl: "paperplane.fill", title: "Submit Request", isFormValid: permissionViewModel.isFormValid(), isLoading: permissionViewModel.isPostSuccess){
                                        let permissionRequest = PermissionRequest(
                                            requestDate: permissionViewModel.selectedDate.toYMD(),
                                            requestTime: permissionViewModel.selectedCheckInTime.toRequestTimeString(),
                                            reason: permissionViewModel.briefReason
                                        )
//
                                        permissionViewModel.updateRequestPermission(permissionId: permissionId, categoryType: permissionViewModel.category, shiftType: permissionViewModel.shiftType, permissionRequest: permissionRequest
                                        )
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
                    if(!isNotification){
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
                                            permissionViewModel.deletePermission(permissionId: permissionId)
                                            isEdit = false
                                            isDelete = true
                                            showPicker = false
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
            }
            .nativeAlert(alert: $alert.alert)
            .onTapGesture {
                hideKeyboard()
            }
            .onChange(of: isEdit) { oldValue, newValue in
                if newValue {
                    permissionViewModel.selectedDate = (permissionViewModel.permissionDetail?.requestDate.toRequestDutyDate()) ?? Date()
                    permissionViewModel.selectedCheckInTime = (permissionViewModel.permissionDetail?.requestTime.toTimeDate()) ?? Date()
                    permissionViewModel.briefReason = permissionViewModel.permissionDetail?.reason ?? ""
                    permissionViewModel.shiftType = permissionViewModel.permissionDetail?.shift ?? .defaultValue
                    permissionViewModel.category = permissionViewModel.permissionDetail?.categoryType ?? ""
                }
            }
            .onAppear{
                permissionViewModel.getRequestPermissionByID(perimissionID: permissionId)
                
            }
        }
    }
}

#Preview {
    NavigationStack{
        PermissionDetailRequestView(role: UserRoles.admin, permissionViewModel: PermissionViewModel())
            .environmentObject(LanguageManager.shared)
    }
}
