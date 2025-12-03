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
    
    @State private var showAlert = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""
    @State private var isSuccess = false
    
    var isNotification: Bool = false
    var body: some View {
        GeometryReader { geometry in
            ScrollView(showsIndicators: false){
                VStack(spacing: 20) {
                    if permissionViewModel.isLoading {
                        NotificationDetailSkeletonView(geometry: geometry)
                    } else {
                    VStack(spacing: 18) {
                        CustomToolBarProfile(
                            geometry: geometry,
                            fullname: permissionViewModel.permissionDetail?.appUser?.fullName ?? "",
                            studentClass: permissionViewModel.permissionDetail?.appUser?.className ?? "PVH",
                            status: permissionViewModel.permissionDetail?.status ?? .pending, imageUrl: permissionViewModel.permissionDetail?.appUser?.userInfo.imageURL ?? "https://i.pinimg.com/736x/75/29/93/7529939a5645116bfbd9044ed049ff37.jpg")
                        Divider()
                        VStack(alignment:.leading, spacing: 20){
                            Text(languageManager.localizedString(forKey: "Request Information"))
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                .foregroundStyle(.prime)
                                .bold()
                            HStack{
                                if isEdit {
                                    VStack{
                                        HStack{
                                            VStack{
                                                CalendaLabel( label: "Date", selectedDate: $permissionViewModel.selectedDate, showDatePicker: $showEndDatePicker, isDateSelected: true)
                                               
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
                                        }
                                        HStack{
                                            if !permissionViewModel.isValidDate(permissionViewModel.selectedDate) {
                                                Text("Permission in Morning Must Be Today")
                                                    .foregroundColor(.red)
                                                    .font(.caption)
                                            }
                                            HStack{
                                                HStack{
                                                    if !permissionViewModel.isValidTime(permissionViewModel.selectedCheckInTime) {
                                                            Text("Permission Must Be After Current time")
                                                                .foregroundColor(.red)
                                                                .font(.caption)
                                                        } else if permissionViewModel.shiftType == .morning && !permissionViewModel.isValidTimeMorning(permissionViewModel.selectedCheckInTime) {
                                                            Text("Morning Permission Must Be Before 10 AM")
                                                                .foregroundColor(.red)
                                                                .font(.caption)
                                                        } else if permissionViewModel.shiftType == .afternoon && !permissionViewModel.isValidTimeAfterNoon(permissionViewModel.selectedCheckInTime) {
                                                            Text("Afternoon Permission Must Be Between 1:30 PM PM and 3 PM")
                                                                .foregroundColor(.red)
                                                                .font(.caption)
                                                        }
                                                }
                                            }
                                        }
                                        
                                    }
                                } else {
                                    DateView(label: "Date", selectedDate: permissionViewModel.permissionDetail?.requestDate ?? " ", iconUrl: "calendar")
//                                    DurationLabel(duration: "10 days", isViewOnly: true)
                                    DateView(label: "Time", selectedDate: permissionViewModel.permissionDetail?.requestTime.toAMPM() ?? "", iconUrl: "clock.arrow.circlepath")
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
                                    DurationLabel(duration: permissionViewModel.permissionDetail?.categoryType?.toReadableTitle() ?? "permission", isViewOnly: true, labelName: "Request Type", iconUrl: "circle.grid.2x2")
                                }
                            }
                            HStack{
                                if isEdit {
                                    VStack(alignment: .leading){
                                        Text(languageManager.localizedString(forKey: "Shift"))
                                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                                        HStack(spacing: 60) {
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
                            
                            if isEdit {
                                TextEditField(label: reasonType, briefReasonPlaceholder: permissionViewModel.permissionDetail?.reason ?? " ", briefReason: $permissionViewModel.briefReason, isViewOnly: false)
                            } else{
                                TextEditField(label: reasonType, briefReasonPlaceholder: permissionViewModel.permissionDetail?.reason ?? "", briefReason: .constant(""), isViewOnly: true)
                                
                            }
                            if permissionViewModel.permissionDetail?.status == .rejected{
                                TextEditField(label: "Reject Reason", briefReasonPlaceholder: permissionViewModel.permissionDetail?.adminResponseDTO?.responseDialog ?? "You can't ask permission", briefReason: .constant(""), isViewOnly: true, height: 80)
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
                }
                .navigationBarTitleDisplayMode(.inline)
                .navigationBarBackButtonHidden(true)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button(action: {
                            dismiss()
                        }) {
                            Image(systemName: "chevron.backward")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(Color.primary)
                                .padding(8)
                                .background(Color.clear)
                        }
                    }
                    
                    ToolbarItem(placement: .principal) {
                        Text("Permission Detail")
                            .font(.headline)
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
                                            showPicker = false
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                                alert.showConfirmation(title: LanguageManager.shared.localizedString(forKey: "are_you_sure_to_delete_permission"), message: LanguageManager.shared.localizedString(forKey: "this_will_delete_the_permission_record"), confirmTitle: languageManager.localizedString(forKey: "ok"), cancelTitle: languageManager.localizedString(forKey: "cancel"), confirmAction: {
                                                    
                                                    permissionViewModel.deletePermission(permissionId: permissionId)
                                                    isEdit = false
                                                    isDelete = true
                                                    showPicker = false
                                                    dismiss()
                                                })
                                            }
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
            
            .onTapGesture {
                hideKeyboard()
            }
            .onChange(of: isEdit) { oldValue, newValue in
                if newValue {
                    permissionViewModel.selectedDate = (permissionViewModel.permissionDetail?.requestDate.toRequestDutyDate()) ?? Date()
                    permissionViewModel.selectedCheckInTime = (permissionViewModel.permissionDetail?.requestTime.toDateTimeP()) ?? Date()
                    permissionViewModel.category = permissionViewModel.permissionDetail?.categoryType ?? ""
                    permissionViewModel.briefReason = permissionViewModel.permissionDetail?.reason ?? ""
                    permissionViewModel.shiftType = permissionViewModel.permissionDetail?.shift ?? .defaultValue
                    
                }
            }
//            .onReceive(permissionViewModel.$permissionDetailResponse) { response in
//                if response?.status == "OK" {
//                    
//                    // Clear form
//                    isSuccess = true
//                    alertTitle = "Update successfully"
//                    alertMessage = "your permission request have been created."
//                    showAlert = true
//                    
//                    permissionViewModel.selectedDate = Date()
//                    permissionViewModel.selectedCheckInTime = Date()
//                    permissionViewModel.briefReason = ""
//                    permissionViewModel.category = ""
//                    permissionViewModel.shiftType = .defaultValue
//                }
//            }
            .onChange(of: permissionViewModel.isPostSuccess) { oldValue, newValue in
                if newValue && isEdit {
                    isSuccess = true
                    alertTitle = "Successfully"
                    alertMessage = "Your leave request has been updated."
                    showAlert = true
                    isEdit = false
                    
                    // Clear form
                    permissionViewModel.selectedDate = Date()
                    permissionViewModel.selectedCheckInTime = Date()
                    permissionViewModel.briefReason = ""
                    permissionViewModel.category = ""
                    permissionViewModel.shiftType = .defaultValue
                    
                    // Reset the success flag
                    permissionViewModel.isPostSuccess = false
                }
            }
            .onReceive(permissionViewModel.$errorResponse) { errorResp in
                guard let errorResp = errorResp else { return }
                isSuccess = false
                alertTitle = "Error"
                alertMessage = errorResp.errors.errorMessage
                showAlert = true
            }
            .alert(alertTitle, isPresented: $showAlert) {
                Button("OK") {
                    if isSuccess {
                        dismiss()
                    }
                }
            } message: {
                Text(alertMessage)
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
