//
//  OverDetailRequestView.swift
//  RDA
//
//  Created by Eang Kimlong on 10/21/25.
//

import SwiftUI


struct OvertimeDetailRequestView : View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) private var dismiss
    
    var requestDetailType = "Overtime"
    var reasonType: String = "Objective"
    var role: String
    
    @State private var showPicker = false
    @State private var isEdit = false
    @State private var isDelete = false
    
    @State private var showPopup = false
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
    @State private var showDeleteAlert = false
    var status : Status = .pending
    
    // alert variable
    @State private var showAlert = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""
    @State private var isSuccess = false
    
    var briefReasonPlaceholder = "eg., Dear teacher I would to ask for a short break"
    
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

        // handle time wrap around midnight
        var durationMinutes = endTotalMinutes - startTotalMinutes
        if durationMinutes < 0 {
            durationMinutes += 24 * 60
        }

        // break time from 12:00PM to 1:30PM
        let breakStart = 12 * 60
        let breakEnd = 13 * 60 + 30

        // compute overlap between working time and break
        let overlapStart = max(startTotalMinutes, breakStart)
        let overlapEnd = min(endTotalMinutes, breakEnd)
        if overlapEnd > overlapStart {
            durationMinutes -= (overlapEnd - overlapStart)
        }

        // convert back to hours and minutes
        let hours = durationMinutes / 60
        let minutes = durationMinutes % 60

        return "\(hours)h \(minutes)mn"
    }
    
    var calendar = Calendar.current

    var startHour: Int {
        Calendar.current.component(.hour, from: selectedStartTime)
    }

    var endHour: Int {
        Calendar.current.component(.hour, from: selectedEndTime)
    }

    var overtimeId: String = ""
    @ObservedObject var overtimeViewModel: OvertimeRequestViewModel
    @StateObject var alertManager = NativeAlertManager.shared
    @StateObject var studentOTViewModel = StaffOvertimeViewModel()
    @StateObject var adminOTViewModel = AdminOvertimeViewModel()
    var isNotification = false
    var body: some View {
        GeometryReader { geometry in
            ScrollView(showsIndicators: false){
                VStack() {
                    if overtimeViewModel.isLoading || overtimeViewModel.overtimeDetailPayload == nil {
                        NotificationDetailSkeletonView(geometry: geometry)
                    } else {
                    VStack(spacing: 20) {
                            CustomToolBarProfile(geometry: geometry, fullname: overtimeViewModel.overtimeDetailPayload?.currentUser?.fullName ?? "Unknown User", studentClass: overtimeViewModel.overtimeDetailPayload?.className ?? "Unknown Class", status: overtimeViewModel.overtimeDetailPayload?.status ?? .pending,imageUrl: overtimeViewModel.overtimeDetailPayload?.currentUser?.userInfo.imageURL ?? "")
                        Divider()
                        VStack(alignment:.leading, spacing: 20){
                            Text(languageManager.localizedString(forKey: "Overtime Information"))
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .title3).pointSize))
                                .foregroundStyle(.prime)
                                .fontWeight(.semibold)
                            HStack{
                                if isEdit {
                                    VStack{
                                        TimePickerLabel(labelName: "Start Time", selectedCheckInTime: $selectedStartTime, isSelectedTime: $isStartTimeSelected, showTimePicker: $showStartTimePicker)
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
                                    VStack{
                                        TimePickerLabel(labelName: "End Time", selectedCheckInTime: $selectedEndTime, isSelectedTime: $isEndTimeSelected, showTimePicker: $showEndTimePicker)
                                    }
                                    .popover(isPresented: $showEndTimePicker, attachmentAnchor: .point(.bottomLeading)) {
                                        VStack{
                                            TimePickerPopup(
                                                isPresented: $showEndTimePicker,
                                                selectedTime: $selectedEndTime,
                                                isSelectedTime: $isEndTimeSelected
                                            )
                                        }
                                        .frame(minWidth: 300)
                                        .presentationCompactAdaptation(.popover)
                                    }
                                } else {
                                    DateView(label: "Start Time", selectedDate: overtimeViewModel.overtimeDetailPayload?.startedTime ?? "--:--:--", iconUrl: "clock.arrow.circlepath")
                                    DateView(label: "End Time", selectedDate: overtimeViewModel.overtimeDetailPayload?.endedTime ?? "--:--:--", iconUrl: "clock.arrow.circlepath")
                                }
                            }
                            HStack{
                                if isEdit{
                                    DurationLabel(duration: duration)
                                    HStack{
                                        CalendaLabel( label: "Date", selectedDate:  $selectedDate, showDatePicker: $showDatePicker)
                                    }
                                    .popover(isPresented: $showDatePicker, attachmentAnchor: .point(.bottom)) {
                                        VStack{
                                            DatePickerPopup(
                                                isPresented: $showDatePicker,
                                                selectedDate: $selectedDate
                                            )
                                        }
                                        .frame(minWidth: 300)
                                        .presentationCompactAdaptation(.popover)
                                    }
                                } else {
                                    DurationLabel(duration: overtimeViewModel.overtimeDetailPayload?.duration.formattedDuration() ?? "--:--:--", isViewOnly: true)
                                    DateView(label: "Date", selectedDate: overtimeViewModel.overtimeDetailPayload?.requestTime.formattedDate() ?? "--:--:--", iconUrl: "calendar")
                                }
                            }
                            if isEdit {
                                TextEditField(label: reasonType, briefReasonPlaceholder:overtimeViewModel.overtimeDetailPayload?.objective ?? briefReasonPlaceholder, briefReason: $briefReason, isViewOnly: false)
                            } else {
                                TextEditField(label: reasonType, briefReasonPlaceholder: overtimeViewModel.overtimeDetailPayload?.objective ?? briefReasonPlaceholder, briefReason: .constant(""), isViewOnly: true)
                            }
                            if overtimeViewModel.overtimeDetailPayload?.status == .rejected {
                                TextEditField(label: "Reject Reason", briefReasonPlaceholder: overtimeViewModel.overtimeDetailPayload?.instructorStandbys.first?.adminResponseDTO?.responseDialog ?? "You can't request overtime", briefReason: .constant(""), isViewOnly: true, height: 80)
                            }
                            if isEdit{
                                HStack{
                                    CustomSubmitRequestButton(iconUrl: "paperplane.fill", title: "Submit Request", isFormValid: isFormatValid()) {
                                        let request = UpdateOvertimeRequest(
                                            requestDate: selectedDate.toRequestDateStringFormat(),
                                            startedTime: selectedStartTime.toRequestTimeString(),
                                            endedTime: selectedEndTime.toRequestTimeString(),
                                            objective: briefReason.trimmingCharacters(in: .whitespaces)
                                        )
                                        Task{
                                            await overtimeViewModel.updateOvertime(
                                                requestBody: request,
                                                overtimeId: overtimeId
                                            )
                                            if overtimeViewModel.isUpdateSuccess?.status == "OK" {
                                                isSuccess = true
                                                alertTitle = "update overtime successfully"
                                                alertMessage = "your overtime request have been updated."
                                                showAlert = true
                                            } else {
                                                isSuccess = false
                                                alertTitle = "warning update overtime"
                                                alertMessage = overtimeViewModel.errorMessage ?? "Something went wrong."
                                                showAlert = true
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        .padding()
                        .padding(.vertical, 10)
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
                        Text("Overtime Detail")
                            .font(.headline)
                    }
                    if (!isNotification){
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
                                            
                                            if isEdit {
                                                if let payload = overtimeViewModel.overtimeDetailPayload {
                                                    if let start = payload.startedTime.toTimeDate() {
                                                        selectedStartTime = start
                                                        isStartTimeSelected = true
                                                    }
                                                    if let end = payload.endedTime.toTimeDate() {
                                                        selectedEndTime = end
                                                        isEndTimeSelected = true
                                                    }
                                                    if let reqDate = payload.requestTime.toRequestDate() {
                                                        selectedDate = reqDate
                                                        showDatePicker = true
                                                    }
                                                    briefReason = payload.objective
                                                }
                                            }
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
                                                alertManager.showConfirmation(title: LanguageManager.shared.localizedString(forKey: "are_you_sure_to_delete_overtime"), message: LanguageManager.shared.localizedString(forKey: "this_will_delete_the_overtime_record"), confirmTitle: languageManager.localizedString(forKey: "ok"), cancelTitle: languageManager.localizedString(forKey: "cancel"), confirmAction: {
                                                    Task{
                                                        await overtimeViewModel.deleteOvertime(overtimeId: overtimeId)
                                                        dismiss()
                                                        isDelete = true
                                                        isEdit = false
                                                        showPicker = false
                                                    }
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
            .alert(alertTitle, isPresented: $showAlert) {
                Button("OK") {
                    if isSuccess {
                        dismiss()
                    }
                }
            } message: {
                Text(alertMessage)
            }
            .onTapGesture {
                hideKeyboard()
            }
            .task {
                print("Total staff overtime records: \(overtimeId)")
                await overtimeViewModel.getOvertimeById(overtimeId: overtimeId)
                adminOTViewModel.getAllStaffOTRequest(
                    date: Date().toRequestDateStringFormat()
                )
//                print("Total staff overtime records: \(adminOTViewModel.overtimeStaffResponseList.count)")
                    
                    
                    if let matchingStandby = adminOTViewModel.overtimeStaffResponseList.first(where: { standbyItem in
                        
                        standbyItem.studentsWithOvertime.contains(where: { student in
                            student.overtimeID == overtimeId
                        })
                    }) {
                        let standbyId = matchingStandby.standbyInstructorID
//                        print("✅ Found Standby ID: \(standbyId)")
//                        print("Duty Date: \(matchingStandby.dutyDate)")
//                        print("Total students with overtime: \(matchingStandby.totalStudentOvertimes)")
                        
                        // Use this standbyId to fetch more details
                        await studentOTViewModel.getStaffOvertimeById(staffId: standbyId)
                    } else {
                        print("⚠️ No matching standby instructor found for overtimeId: \(overtimeId)")
                        print("Searched through \(adminOTViewModel.overtimeStaffResponseList.count) records")
                    }
            }
        }
    }
    private func isFormatValid() -> Bool {
        //  Objective must not be blank
        let trimmed = briefReason.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return false }
        
        // Objective length must be 10–255
        guard trimmed.count >= 10 && trimmed.count <= 255 else { return false }
        
        //Duty date must not be in the past
        let today = Calendar.current.startOfDay(for: Date())
        let selectedDay = Calendar.current.startOfDay(for: selectedDate)
        guard selectedDay >= today else { return false }
        
        //Start time must be selected
        guard isStartTimeSelected else { return false }
        
        // End time must be selected
        guard isEndTimeSelected else { return false }
        
        // End time must be after start time
        guard selectedEndTime > selectedStartTime else { return false }
        
        // All validations passed
        return true
    }

}


#Preview {
    NavigationStack{
        ZStack{
            Color.background.ignoresSafeArea()
            OvertimeDetailRequestView(role: "student", overtimeViewModel: OvertimeRequestViewModel())
                .environmentObject(LanguageManager.shared)
        }
    }
}
