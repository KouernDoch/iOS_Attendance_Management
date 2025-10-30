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
    @State private var category : String = ""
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
    
    var body: some View {
        GeometryReader{(geo) in
            
            ScrollView(showsIndicators: false){
                VStack(spacing: 25){
                    CustomHeaderRequest(title: "Leave Request", caption: "Submit a request to access your location", warning: "10", permission: "0")
                    
                    VStack(alignment: .leading){
                        Text(languageManager.localizedString(forKey: "Category"))
                            .foregroundStyle(.blac)
                        CategorySelectionPopup(selectedCategory: $category, geometry: geo, typeRequest: "Leave Request")
                    }
                    HStack{
                        VStack{
                            CalendaLabel( label: "Start Date", selectedDate: $selectedStartDate, showDatePicker: $showStartDatePicker)
                        }
                        .popover(isPresented: $showStartDatePicker, attachmentAnchor: .point(.bottomTrailing)) {
                            VStack{
                                DatePickerPopup(
                                    isPresented: $showStartDatePicker,
                                    selectedDate: $selectedStartDate
                                )
                            }
                            .frame(minWidth: 300)
                            .presentationCompactAdaptation(.popover)
                        }
                        VStack{
                            CalendaLabel( label: "End Date", selectedDate: $selectedEndDate, showDatePicker: $showEndDatePicker)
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
                .padding(.top, -15)
                .padding()
                .toolbarBackground(.visible, for: .navigationBar)
                .toolbar() {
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
    }
}

#Preview {
    NavigationStack{
        LeaveRequestView()
            .environmentObject(LanguageManager.shared)
    }
}
