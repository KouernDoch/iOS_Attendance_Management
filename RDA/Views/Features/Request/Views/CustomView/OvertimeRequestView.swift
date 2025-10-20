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
    
    // Computed property for duration calculation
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
        
        // Handle case where end time is next day
        if durationMinutes < 0 {
            durationMinutes += 24 * 60
        }
        
        let hours = durationMinutes / 60
        let minutes = durationMinutes % 60
        
        return String(format: "%02d:%02d", hours, minutes)
    }
    
    var body: some View {
        VStack(spacing: 15){
            HStack{
                Spacer()
                Button(action:{
                    dismiss()
                }){
                   Image(systemName: "multiply")
                        .foregroundStyle(.gra)
                }
            }
            VStack(alignment: .center ,spacing: 5){
                Text(languageManager.localizedString(forKey: "Overtime Request"))
                Text(languageManager.localizedString(forKey: "Submit a request to access your location"))
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption1).pointSize))
                    .foregroundStyle(.gra)
            }
            
            CalendaLabel( label: "Date", selectedDate: $selectedDate, showDatePicker: $showDatePicker)
            
            HStack{
                TimePickerLabel(labelName: "Start Time", selectedCheckInTime: $selectedStartTime, isSelectedTime: $isStartTimeSelected, showTimePicker: $showStartTimePicker)
                TimePickerLabel(labelName: "End Time", selectedCheckInTime: $selectedEndTime, isSelectedTime: $isEndTimeSelected, showTimePicker: $showEndTimePicker)
            }
            
            DurationLabel(duration: duration)
            
            TextEditField(label: "Brief Reason", briefReasonPlaceholder: briefReasonPlaceholder, briefReason: $briefReason)
            Spacer()
            
            CustomSubmitRequestButton(iconUrl: "paperplane.fill", title: "Submit Request"){
                
            }
            
            //Spacer()
        }
        .padding(.top, 0)
        .padding()
        .overlay(alignment: .center){
            if showDatePicker {
                DatePickerPopup(
                    isPresented: $showDatePicker,
                    selectedDate: $selectedDate
                )
                .offset(y: 190)
            }
            
            if showStartTimePicker {
                TimePickerPopup(
                    isPresented: $showStartTimePicker,
                    selectedTime: $selectedStartTime,
                    isSelectedTime: $isStartTimeSelected
                )
                .offset(y: 35)
                .zIndex(1)
            }
            
            if showEndTimePicker {
                TimePickerPopup(
                    isPresented: $showEndTimePicker,
                    selectedTime: $selectedEndTime,
                    isSelectedTime: $isEndTimeSelected
                )
                .offset(y: 35)
                .zIndex(1)
            }
        }
    }
}

#Preview {
    OvertimeRequestView()
        .environmentObject(LanguageManager.shared)
}
