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
    @State var selectedDate = Date()
    @State private var showStartTimePicker = false
    @State private var showEndTimePicker = false
    @State private var selectedStartTime = Date()
    @State private var selectedEndTime = Date()
    @State private var isTicked = false
    @State private var shiftType: ShiftType = .defaultValue
    @State private var briefReason : String = ""
    @State private var isStartTimeSelected: Bool = false
    @State private var isEndTimeSelected: Bool = false
    
    // alert variable
    @State private var showAlert = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""
    @State private var isSuccess = false
    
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
    
    @ObservedObject var overViewModel : OvertimeRequestViewModel
    @StateObject var alert = NativeAlertManager.shared
    var isDateSelected: Bool = false
    var isSelectable = true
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
                    CalendaLabel( label: "Date", selectedDate: $selectedDate, showDatePicker: $showDatePicker, isDateSelected: isDateSelected, isSelectedAble: isSelectable)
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
                    
                    let request = CreateOvertimeRequestResponse(
                        requestDate: selectedDate.toRequestDateStringFormat(),
                        startedTime: selectedStartTime.toRequestTimeString(),
                        endedTime: selectedEndTime.toRequestTimeString(),
                        objective: briefReason.trimmingCharacters(in: .whitespaces)
                    )
                    Task{
                        await overViewModel.createOvertime(requestBody: request)
                        if overViewModel.isCreateSuccess?.status == "CREATED" {
                            isSuccess = true
                            alertTitle = "create overtime successfully"
                            alertMessage = "your overtime request have been created."
                            showAlert = true
                        } else {
                            isSuccess = false
                            alertTitle = "warning create overtime"
                            alertMessage = overViewModel.errorMessage ?? "Something went wrong."
                            showAlert = true
                        }
                    }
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
//        .onAppear{
//            Task{
//                if !networkMonitor.isConnected {
//                            showNoInternetSheet = true
//                            return
//                        }
//                if  !profileViewModel.hasLoad{
//                    await profileViewModel.loadAdminProfile()
//                    profileViewModel.hasLoad = true
//                }
//            }
//        }
//        .sheet(isPresented: $showNoInternetSheet) {
//            NoInternetSheetView(
//                networkMonitor: networkMonitor,
//                isPresented: $showNoInternetSheet
//            )
//        }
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
    NavigationView{
        OvertimeRequestView(overViewModel: OvertimeRequestViewModel())
            .environmentObject(LanguageManager.shared)
            //.environmentObject(MockDataViewModel.shared)
    }
}
