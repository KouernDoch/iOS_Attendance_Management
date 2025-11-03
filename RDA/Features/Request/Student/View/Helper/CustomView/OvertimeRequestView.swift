//
//  OvertimeRequestView.swift
//  RDA
//
//  Created by Eang Kimlong on 10/15/25.
//

import SwiftUI
import Foundation

struct OvertimeRequestView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) private var dismiss
    @State private var isRotated = false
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
    var briefReasonPlaceholder = "eg., Dear teacher I would to ask for a short break"
    
    var calendar = Calendar.current

    var startHour: Int {
        Calendar.current.component(.hour, from: selectedStartTime)
    }

    var endHour: Int {
        Calendar.current.component(.hour, from: selectedEndTime)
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
//    @EnvironmentObject var mockDataViewModel: MockDataViewModel
    private var mockDataViewModel = MockDataViewModel.shared
    var body: some View {
        ScrollView(){
            VStack(spacing: 20){
                VStack(alignment: .center ,spacing: 5){
                    Text(languageManager.localizedString(forKey: "Overtime Request"))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                    Text(languageManager.localizedString(forKey: "Submit a request to access your location"))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                        .foregroundStyle(.gra)
                }
                HStack{
                    CalendaLabel( label: "Date", selectedDate: $selectedDate, showDatePicker: $showDatePicker)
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
                
                HStack{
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
                }
                
                DurationLabel(duration: duration)
                
                TextEditField(label: "Brief Reason", briefReasonPlaceholder: briefReasonPlaceholder, briefReason: $briefReason)
                Spacer()
                
                CustomSubmitRequestButton(iconUrl: "paperplane.fill", title: "Submit Request", isFormValid: isFormatValid()) {
                    
                    let startedTime = EdTime(hour: startHour, minute: 0, second: 0, nano: 0)
                    let endedTime = EdTime(hour: endHour, minute: 0, second: 0, nano: 0)
                    

                    let user = CurrentUserInfo(
                        userID: UUID().uuidString,
                        fullName: "Mock User",
                        email: "mock@company.com",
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
                    
                    mockDataViewModel.addOvertime(newOvertime)
                    mockDataViewModel.refreshAllLists()
                    dismiss()
                }

                
                //Spacer()
            }
            .padding(.top, -15)
            .padding()
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action:{
                        dismiss()
                    }){
                        Image(systemName: "multiply")
                            .resizable()
                            .foregroundStyle(.gra)
                            .frame(width: 20 , height: 20)
                    }
                }
            }
        }
        .onTapGesture {
            hideKeyboard()
        }
    }
    
    private func isFormatValid() -> Bool {
        return !briefReason.isEmpty
//               selectedDate >= Date() &&
//               selectedStartTime >= Date() &&
//               selectedEndTime >= selectedStartTime
    }
    
}

#Preview {
    NavigationView{
        OvertimeRequestView()
            .environmentObject(LanguageManager.shared)
            //.environmentObject(MockDataViewModel.shared)
    }
}
