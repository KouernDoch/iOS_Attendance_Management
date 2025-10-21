//
//  LeaveRequestView.swift
//  RDA
//
//  Created by Eang Kimlong on 10/15/25.
//

import SwiftUI
import Foundation

struct LeaveRequestView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) private var dismiss
    @State private var isRotated = false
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
    var briefReasonPlaceholder = "eg., Dear teacher I would to ask for a short break"
    
    // Computed property for duration calculation based on dates
    var duration: String {
        let calendar = Calendar.current
        let daysBetween = calendar.dateComponents([.day], from: selectedStartDate, to: selectedEndDate).day ?? 0
        
        if daysBetween < 0 {
            return "0 days"
        } else if daysBetween == 0 {
            return "0 day"
        } else {
            return "\(daysBetween) days"
        }
    }
    
    var body: some View {
        VStack(spacing: 15){
            CustomHeaderRequest(title: "Leave Request", caption: "Submit a request to access your location", warning: "10", permission: "0")
            HStack{
                CalendaLabel( label: "Start Date", selectedDate: $selectedStartDate, showDatePicker: $showStartDatePicker)
                CalendaLabel( label: "End Date", selectedDate: $selectedEndDate, showDatePicker: $showEndDatePicker)
            }
            
            VStack(alignment: .leading){
                Text(languageManager.localizedString(forKey: "Shift"))
                HStack() {
                    TickLabelView(shiftType: $shiftType, label: ShiftType.morning)
                    Spacer()
                    TickLabelView(shiftType: $shiftType, label: ShiftType.afternoon)
                    Spacer()
                    TickLabelView(shiftType: $shiftType, label: ShiftType.fullday)
                }
                .frame(maxWidth: .infinity)
            }
            
            DurationLabel(duration: duration)
            
            TextEditField(label: "Brief Reason", briefReasonPlaceholder: briefReasonPlaceholder, briefReason: $briefReason)
            Spacer()
            
            CustomSubmitRequestButton(iconUrl: "paperplane.fill", title: "Submit Request"){
                
            }
            
            Spacer()
        }
        .padding(.top, 0)
        .padding()
        .overlay(alignment: .center){
            if showStartDatePicker {
                DatePickerPopup(
                    isPresented: $showStartDatePicker,
                    selectedDate: $selectedStartDate
                )
                .offset(y: 115)
            }
            
            if showEndDatePicker {
                DatePickerPopup(
                    isPresented: $showEndDatePicker,
                    selectedDate: $selectedEndDate
                )
                .offset(y: 115)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbarBackground(.clear, for: .navigationBar)
        .shadow(radius: 0.5)
        .background(Color.background)
        //.toolbarBackground(.visible, for: .navigationBar)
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
}

#Preview {
    NavigationStack{
        LeaveRequestView()
            .environmentObject(LanguageManager.shared)
    }
}
