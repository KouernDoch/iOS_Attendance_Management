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
    @FocusState private var isReasonFocused: Bool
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
    
    @State private var showAlert = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""
    @State private var isSuccess = false
    
    @ObservedObject var leaveViewModel: LeaveRequestViewModel
    @StateObject private var alert = NativeAlertManager.shared
    
    private var isSubmitEnabled: Bool {
        leaveViewModel.isStartBeforeOrEqualEnd &&
        !leaveViewModel.isWeekend(leaveViewModel.startDate) &&
        !leaveViewModel.isWeekend(leaveViewModel.endDate) &&
        leaveViewModel.shiftType != .defaultValue
    }
    var body: some View {
        GeometryReader{(geo) in
            
            ScrollView(showsIndicators: false){
                VStack(spacing: 25){
                    CustomHeaderRequest(title: "Leave Request", caption: "Submit a request to access your location", warning: "10", permission: "0")
                    
//                    VStack(alignment: .leading){
//                        Text(languageManager.localizedString(forKey: "Category"))
//                            .foregroundStyle(.blac)
//                        CategorySelectionPopup(selectedCategory: $category, geometry: geo, typeRequest: "Leave Request")
//                    }
                    HStack{
                        VStack(alignment: .leading){
                            CalendaLabel( label: "Start Date", selectedDate: $leaveViewModel.startDate, showDatePicker: $showStartDatePicker)
                                
                          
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
                            CalendaLabel( label: "End Date", selectedDate: $leaveViewModel.endDate, showDatePicker: $showEndDatePicker)
                    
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
                    
                    VStack(alignment: .leading){
                        Text(languageManager.localizedString(forKey: "Shift"))
                        HStack() {
                            TickLabelView(shiftType: $leaveViewModel.shiftType, label: ShiftType.morning)
                            Spacer()
                            TickLabelView(shiftType: $leaveViewModel.shiftType, label: ShiftType.afternoon)
                            Spacer()
                            TickLabelView(shiftType: $leaveViewModel.shiftType, label: ShiftType.fullday)
                        }
                        .frame(maxWidth: .infinity)
                    }
                    
//                    DurationLabel(duration: duration)
                    
                    briefReasonInputBox
                    Spacer()
                    
                    CustomSubmitRequestButton(iconUrl: "paperplane.fill", title: "Submit Request", isFormValid: isSubmitEnabled, isLoading: leaveViewModel.isPostSuccess){
                        let leaveRequest = StudentLeaveRequest(
                            startedDate: leaveViewModel.startDate.toRequestDateStringFormat(),
                            endedDate: leaveViewModel.endDate.toRequestDateStringFormat(),
                            reason: leaveViewModel.briefReason)
                        leaveViewModel.postLeaveRequest(shiftType: leaveViewModel.shiftType, leaveRequest: leaveRequest)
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
            .onAppear{
                leaveViewModel.shiftType = .defaultValue
                leaveViewModel.briefReason = ""
            }
            .onReceive(leaveViewModel.$errorResponse) { errorResp in
                guard let errorResp = errorResp else { return }
                isSuccess = false
                alertTitle = "Error"
                alertMessage = errorResp.errors.errorMessage
                showAlert = true
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    leaveViewModel.errorResponse = nil
                }
            }
            .onChange(of: leaveViewModel.isPostSuccess) { oldValue, newValue in
                if newValue {
                    isSuccess = true
                    alertTitle = "Successfully"
                    alertMessage = "Your leave request has been Created."
                    showAlert = true
                    
                    
                    // Clear form
                    leaveViewModel.briefReason = ""
                    leaveViewModel.shiftType = .defaultValue
                    leaveViewModel.startDate = Date.now
                    leaveViewModel.endDate = Date.now
                    
                    // Reset the success flag
                    leaveViewModel.isPostSuccess = false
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
        }
    }
    
    @ViewBuilder
    private var briefReasonInputBox: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(languageManager.localizedString(forKey: "Brief Reason"))
                .font(.custom(languageManager.getFont(), size: 14))
                .fontWeight(.semibold)
                .foregroundStyle(colorScheme == .dark ? .white : .blac)

            ZStack(alignment: .topLeading) {
                TextEditor(text: $leaveViewModel.briefReason)
                    .focused($isReasonFocused)
                    .font(.custom(languageManager.getFont(), size: 14))
                    .foregroundStyle(colorScheme == .dark ? .white : Color(.label))
                    .scrollContentBackground(.hidden)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .frame(height: 140)
                    .background(Color.clear)

                if leaveViewModel.briefReason.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text(languageManager.localizedString(forKey: briefReasonPlaceholder))
                        .font(.custom(languageManager.getFont(), size: 13))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 15)
                        .padding(.vertical, 16)
                        .allowsHitTesting(false)
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(colorScheme == .dark ? Color.white.opacity(0.06) : Color.white)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(
                        isReasonFocused
                        ? Color.prime.opacity(0.55)
                        : Color.gray.opacity(colorScheme == .dark ? 0.45 : 0.15),
                        lineWidth: isReasonFocused ? 1.5 : 1
                    )
            )
            .shadow(color: .black.opacity(colorScheme == .dark ? 0 : 0.04), radius: 4, x: 0, y: 2)
        }
    }
    
}

#Preview {
    NavigationStack{
        LeaveRequestView(leaveViewModel: LeaveRequestViewModel())
            .environmentObject(LanguageManager.shared)
    }
}
