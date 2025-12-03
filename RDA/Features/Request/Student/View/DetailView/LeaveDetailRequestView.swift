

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
    
    

    
    var leaveId: String = ""
    @ObservedObject var leaveViewModel: LeaveRequestViewModel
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
                    if leaveViewModel.isLoading {
                        NotificationDetailSkeletonView(geometry: geometry)
                    } else {
                    VStack(spacing: 18) {
                        CustomToolBarProfile(geometry: geometry, fullname: leaveViewModel.leaveRequestDetailResponse?.appUser?.fullName ?? "", studentClass: leaveViewModel.leaveRequestDetailResponse?.appUser?.className ?? "PVH", status: leaveViewModel.leaveRequestDetailResponse?.statusType ?? .pending, imageUrl: leaveViewModel.leaveRequestDetailResponse?.appUser?.userInfo.imageURL ?? "https://i.pinimg.com/736x/75/29/93/7529939a5645116bfbd9044ed049ff37.jpg")
                        Divider()
                        VStack(alignment:.leading, spacing: 20){
                            Text(languageManager.localizedString(forKey: "Request Information"))
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                .foregroundStyle(.prime)
                                .bold()
                            if isEdit{
                                if role == .staff{
                                    VStack(alignment: .leading){
                                        Text(languageManager.localizedString(forKey: "Category"))
                                            .foregroundStyle(.blac)
                                        CategorySelectionPopup(selectedCategory: $category, geometry: geometry, typeRequest: "Leave Request")
                                    }
                                }
                                HStack{
                                    VStack{
                                        CalendaLabel( label: "Start Date", selectedDate: $leaveViewModel.startDate, showDatePicker: $showStartDatePicker, isDateSelected: true)
                                    }
                                    .popover(isPresented: $showStartDatePicker, attachmentAnchor: .point(.bottomTrailing)) {
                                        VStack{
                                            DatePickerPopup(
                                                isPresented: $showStartDatePicker,
                                                selectedDate: $leaveViewModel.startDate
                                            )
                                        }
                                        .frame(minWidth: 300)
                                        .presentationCompactAdaptation(.popover)
                                    }
                                    VStack{
                                        CalendaLabel( label: "End Date", selectedDate: $leaveViewModel.endDate, showDatePicker: $showEndDatePicker, isDateSelected: true)
                                    }
                                    .popover(isPresented: $showEndDatePicker, attachmentAnchor: .point(.bottomTrailing)) {
                                        VStack{
                                            DatePickerPopup(
                                                isPresented: $showEndDatePicker,
                                                selectedDate: $leaveViewModel.endDate
                                            )
                                        }
                                        .frame(minWidth: 300)
                                        .presentationCompactAdaptation(.popover)
                                    }
                                    
                                    VStack(alignment: .leading){
                                        if leaveViewModel.isWeekend(leaveViewModel.startDate) || leaveViewModel.isWeekend(leaveViewModel.endDate) {
                                            Text("Can not request leave on weekend")
                                                .foregroundColor(.red)
                                                .font(.caption)
                                        }
                                        if !leaveViewModel.isStartBeforeOrEqualEnd{
                                            Text("Start date must be before or Equal end date")
                                                .foregroundColor(.red)
                                                .font(.caption)
                                        }
                                    }
                                }
                            } else {
                                if role == .staff {
                                    DurationLabel(duration: "Leave Early", isViewOnly: true, labelName: "Request Type", iconUrl: "circle.grid.2x2")
                                }
                                HStack{
                                    DateView(label: "Start Date", selectedDate: leaveViewModel.leaveRequestDetailResponse?.startedDate ?? "")
                                    DateView(label: "End Date", selectedDate: leaveViewModel.leaveRequestDetailResponse?.endedDate ?? "")
                                }
                            }
                            
                            HStack{
                                if isEdit {
                                    VStack(alignment: .leading){
                                        Text(languageManager.localizedString(forKey: "Shift"))
                                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                        HStack() {
                                            TickLabelView(shiftType: $leaveViewModel.shiftType, label: ShiftType.morning)
                                            TickLabelView(shiftType: $leaveViewModel.shiftType, label: ShiftType.afternoon)
                                            TickLabelView(shiftType: $leaveViewModel.shiftType, label: ShiftType.fullday)
                                        }
                                    }
                                } else {
                                    DurationLabel(
                                        duration: calculateDuration(
                                            startedDate: leaveViewModel.leaveRequestDetailResponse?.startedDate ?? "",
                                            endedDate: leaveViewModel.leaveRequestDetailResponse?.endedDate ?? ""),
                                        isViewOnly: true
                                    )

                                    FieldView(labelName: "Shift", text: leaveViewModel.leaveRequestDetailResponse?.shiftType.rawValue.toReadableTitle() ?? "")
                                }
                            }
                
                            HStack{
                                if isEdit{
                                    TextEditField(label: reasonType, briefReasonPlaceholder: leaveViewModel.leaveRequestDetailResponse?.reason ?? "", briefReason: $leaveViewModel.briefReason, isViewOnly: false, height: 180)
                                } else {
                                        TextEditField(label: reasonType, briefReasonPlaceholder: leaveViewModel.leaveRequestDetailResponse?.reason ?? "", briefReason: .constant(""), isViewOnly: true, height: 160)
                                }
                            }
                            if leaveViewModel.leaveRequestDetailResponse?.statusType == .rejected {
                                TextEditField(label: "Reject Reason", briefReasonPlaceholder: leaveViewModel.leaveRequestDetailResponse?.adminResponseDTO?.responseDialog ?? "You can't ask for leave", briefReason: .constant(""), isViewOnly: true, height: 80)
                            }
                            if isEdit{
                                HStack{
                                    CustomSubmitRequestButton(iconUrl: "paperplane.fill", title: "Submit Request", isFormValid: leaveViewModel.isValid, isLoading: leaveViewModel.isPostSuccess){
                                        let leaveRequest = StudentLeaveRequest(startedDate: leaveViewModel.startDate.toRequestDateStringFormat(), endedDate: leaveViewModel.endDate.toRequestDateStringFormat(), reason: leaveViewModel.briefReason)
                                        leaveViewModel.updateLeaveRequest(leaveId: leaveId, shiftType: leaveViewModel.shiftType, leaveRequest: leaveRequest)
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
                        Text("Leave Detail")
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
                                                alert.showConfirmation(title: LanguageManager.shared.localizedString(forKey: "are_you_sure_to_delete_leave_request"), message: LanguageManager.shared.localizedString(forKey: "this_will_delete_the_leave_request_record"), confirmTitle: languageManager.localizedString(forKey: "ok"), cancelTitle: languageManager.localizedString(forKey: "cancel"), confirmAction: {
                                                    
                                                    leaveViewModel.deleteLeaveRequestById(leaveId: leaveId)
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
            .onChange(of: isEdit) { oldValue,newValue in
                if newValue {
                    //leaveViewModel.category = leaveViewModel.leaveRequestDetailResponse?.leaveType ?? ""
                    leaveViewModel.startDate = (leaveViewModel.leaveRequestDetailResponse?.startedDate.toRequestDutyDate()) ?? Date()
                    leaveViewModel.endDate = (leaveViewModel.leaveRequestDetailResponse?.endedDate.toRequestDutyDate()) ?? Date()
                    leaveViewModel.shiftType = leaveViewModel.leaveRequestDetailResponse?.shiftType ?? .defaultValue
                    leaveViewModel.briefReason = leaveViewModel.leaveRequestDetailResponse?.reason ?? ""
                }
            }
//            .onReceive(leaveViewModel.$leaveDetailResponse) { response in
//                if response?.status == "OK" {
//                    isSuccess = true
//                    alertTitle = "Update successfully"
//                    alertMessage = "your leave request have been update"
//                    showAlert = true
//                    
//                    // Clear form
//                    leaveViewModel.briefReason = ""
//                    leaveViewModel.shiftType = .defaultValue
//                    leaveViewModel.startDate = Date.now
//                    leaveViewModel.endDate = Date.now
//                }
//            }
            .onChange(of: leaveViewModel.isPostSuccess) { oldValue, newValue in
                if newValue && isEdit {
                    isSuccess = true
                    alertTitle = "Successfully"
                    alertMessage = "Your leave request has been updated."
                    showAlert = true
                    isEdit = false
                    
                    // Clear form
                    leaveViewModel.briefReason = ""
                    leaveViewModel.shiftType = .defaultValue
                    leaveViewModel.startDate = Date.now
                    leaveViewModel.endDate = Date.now
                    
                    // Reset the success flag
                    leaveViewModel.isPostSuccess = false
                }
            }
            .onReceive(leaveViewModel.$errorResponse) { errorResp in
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
                leaveViewModel.getLeaveRequestById(leaveId: leaveId)
            }
           
        }
        
    }
    
    private func calculateDuration(startedDate: String, endedDate: String) -> String {
        let possibleFormats = [
            "yyyy-MM-dd",
            "dd MMMM yyyy",
            "dd MMM yyyy"
        ]
        
        let locale = Locale(identifier: "en_US_POSIX")
        var startDateObj: Date?
        var endDateObj: Date?
        
        for format in possibleFormats {
            let formatter = DateFormatter()
            formatter.dateFormat = format
            formatter.locale = locale
            
            if startDateObj == nil {
                startDateObj = formatter.date(from: startedDate)
            }
            if endDateObj == nil {
                endDateObj = formatter.date(from: endedDate)
            }
            
            if startDateObj != nil && endDateObj != nil {
                break
            }
        }
        
        guard let start = startDateObj, let end = endDateObj else {
            return ""
        }
        
        
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: start, to: end)
        let days = (components.day ?? 0) + 1  // +1 to include both start and end
        
        
        return days == 1 ? "1 day" : "\(days) days"
    }

}

#Preview {
    NavigationStack{
        LeaveDetailRequestView(role: UserRoles.staff,leaveId: "", leaveViewModel: LeaveRequestViewModel())
            .environmentObject(LanguageManager.shared)
            //.preferredColorScheme(.dark)
    }
}
