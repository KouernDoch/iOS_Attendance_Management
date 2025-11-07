//
//  OverDetailRequestView.swift
//  RDA
//
//  Created by Eang Kimlong on 10/21/25.
//

import SwiftUI

extension EdTime {
    func toString() -> String {
        return String(format: "%02d:%02d:%02d", hour, minute, second)
    }
}

struct OvertimeDetailRequestView : View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) private var dismiss
    
    var requestDetailType = "Overtime"
    var reasonType: String = "Objective"
    var role: UserRoles
    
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
    var status : Status = .pending
    var briefReasonPlaceholder = "I kindly request to attend my thesis defense."
    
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
    
    var calendar = Calendar.current

    var startHour: Int {
        Calendar.current.component(.hour, from: selectedStartTime)
    }

    var endHour: Int {
        Calendar.current.component(.hour, from: selectedEndTime)
    }

    var overtimeId: String = ""
    @ObservedObject var mockDataViewModel: MockDataViewModel
    var body: some View {
        GeometryReader { geometry in
            ScrollView(showsIndicators: false){
                VStack() {
                    VStack(spacing: 20) {
                        CustomToolBarProfile(geometry: geometry, fullname: mockDataViewModel.overtimeDetail?.currentUser.fullName ?? "Unknown User", studentClass: mockDataViewModel.overtimeDetail?.currentUser.userInfo.university ?? "Unknown Class", status: mockDataViewModel.overtimeDetail?.status ?? .pending)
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
                                    DateView(label: "Start Time", selectedDate: mockDataViewModel.overtimeDetail?.startedTime.toString() ?? "--:--:--", iconUrl: "clock.arrow.circlepath")
                                    DateView(label: "End Time", selectedDate: mockDataViewModel.overtimeDetail?.endedTime.toString() ?? "--:--:--", iconUrl: "clock.arrow.circlepath")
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
                                    DurationLabel(duration: mockDataViewModel.overtimeDetail?.duration ?? "--:--:--", isViewOnly: true)
                                    DateView(label: "Date", selectedDate: mockDataViewModel.overtimeDetail?.requestTime ?? "--:--:--", iconUrl: "calendar")
                                }
                            }
                            if isEdit {
                                TextEditField(label: reasonType, briefReasonPlaceholder: briefReasonPlaceholder, briefReason: $briefReason, isViewOnly: false)
                            } else {
                                TextEditField(label: reasonType, briefReasonPlaceholder: mockDataViewModel.overtimeDetail?.objective ?? briefReasonPlaceholder, briefReason: .constant(""), isViewOnly: true)
                            }
                            
                            if isEdit{
                                HStack{
                                    CustomSubmitRequestButton(iconUrl: "paperplane.fill", title: "Submit Request", /*isFormValid: isFormatValid()*/) {
                                        
                                        let startedTime = EdTime(hour: startHour, minute: 0, second: 0, nano: 0)
                                        let endedTime = EdTime(hour: endHour, minute: 0, second: 0, nano: 0)
                                        

                                        let user = CurrentUserInfo(
                                            userID: mockDataViewModel.overtimeDetail?.currentUser.userID ?? "",
                                            fullName: mockDataViewModel.overtimeDetail?.currentUser.fullName ?? "",
                                            email: mockDataViewModel.overtimeDetail?.currentUser.email ?? "",
                                            userInfo: UserInfoOvertime(
                                                role: mockDataViewModel.leaveDetail?.appUser.userInfo.role ?? "",
                                                imageURL: mockDataViewModel.leaveDetail?.appUser.userInfo.imageURL ?? "",
                                                university: mockDataViewModel.leaveDetail?.appUser.userInfo.university ?? ""
                                            ),
                                            createdAt: ISO8601DateFormatter().string(from: Date()),
                                            updatedAt: ISO8601DateFormatter().string(from: Date())
                                        )
                                        
                                        let newOvertime = PayloadItem(
                                            overtimeID: UUID().uuidString,
                                            requestTime: selectedDate.formatted(.dateTime.month(.abbreviated).day().year()),
                                            startedTime: startedTime,
                                            endedTime: endedTime,
                                            objective: briefReason,
                                            duration: "\(endHour - startHour) hours",
                                            status: .pending,
                                            isWeekDay: true,
                                            rejectionReason: "",
                                            currentUser: user,
                                            createdAt: ISO8601DateFormatter().string(from: Date()),
                                            updatedAt: ISO8601DateFormatter().string(from: Date())
                                        )
                                        
                                        mockDataViewModel.updateOvertime(by: overtimeId, with: newOvertime)
                                        mockDataViewModel.refreshAllLists()
                                        dismiss()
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
                        Text("Overtime Detail")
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
                                        mockDataViewModel.deleteOvertime(by: overtimeId)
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
                mockDataViewModel.getOvertimeById(overtimeId)
            }
        }
    }
}


#Preview {
    NavigationStack{
        ZStack{
            Color.background.ignoresSafeArea()
            OvertimeDetailRequestView(role: UserRoles.admin, mockDataViewModel: MockDataViewModel())
                .environmentObject(LanguageManager.shared)
        }
    }
}
