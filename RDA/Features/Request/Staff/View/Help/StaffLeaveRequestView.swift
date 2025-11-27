//
//  LeaveRequestView.swift
//  RDA
//
//  Created by Eang Kimlong on 10/15/25.
//

import SwiftUI
import Foundation

struct StaffLeaveRequestView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) private var dismiss
    @State private var category : String = ""
    @State private var isRotated = false
    @State private var showPopup = false
    @State private var showStartDatePicker = false
    @State private var showEndDatePicker = false
   
    @State private var showStartTimePicker = false
    @State private var showEndTimePicker = false
   
    @State private var isTicked = false
    
    @State private var showAlert = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""
    @State private var isSuccess = false
    
    @State private var isStartTimeSelected: Bool = false
    @State private var isEndTimeSelected: Bool = false
    var briefReasonPlaceholder = "eg., Dear teacher I would to ask for a short break"

    @Binding var isPresented: Bool
    
    @ObservedObject var leaveViewModel: StaffLeaveRequestViewModel
    @StateObject private var alert = NativeAlertManager.shared
    var body: some View {
        GeometryReader{(geo) in
            
            ScrollView(showsIndicators: false){
                VStack(spacing: 25){
                    CustomHeaderRequest(title: "Leave Request", caption: "Submit a request to access your location", warning: "10", permission: "0")
                    
                    VStack(alignment: .leading){
                        Text(languageManager.localizedString(forKey: "Category"))
                            .foregroundStyle(.blac)
                        CategorySelectionPopup(selectedCategory: $leaveViewModel.category, geometry: geo, typeRequest: "Leave Request")
                    }
                    HStack{
                        VStack{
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
                    
                    TextEditField(label: "Brief Reason", briefReasonPlaceholder: briefReasonPlaceholder, briefReason: $leaveViewModel.briefReason)
                    Spacer()
                    
                    CustomSubmitRequestButton(iconUrl: "paperplane.fill", title: "Submit Request", isFormValid: leaveViewModel.isValid, isLoading: leaveViewModel.isPostSuccess){
                        let leaveRequest = StaffLeaveRequest(
                            startedDate: leaveViewModel.startDate.toRequestDateStringFormat(),
                            endedDate: leaveViewModel.endDate.toRequestDateStringFormat(),
                            reason: leaveViewModel.briefReason)
                        leaveViewModel.postLeaveRequest(categoryType: leaveViewModel.category, shiftType: leaveViewModel.shiftType, leaveRequest: leaveRequest)
                        if leaveViewModel.leaveRequestResponse?.status == "CREATED" {
                            isSuccess = true
                            alertTitle = "create leave request successfully"
                            alertMessage = "your leave request have been created."
                            showAlert = true
                            
                            
                            leaveViewModel.briefReason = ""
                            leaveViewModel.category = ""
                            leaveViewModel.shiftType = .defaultValue
                            leaveViewModel.startDate = Date.now
                            leaveViewModel.endDate = Date.now
                        }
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
//            .onReceive(leaveViewModel.$leaveDetailResponse) { response in
//                if response?.status == "CREATED" {
//                    isSuccess = true
//                    alertTitle = "Successfully"
//                    alertMessage = "your leave request have been created."
//                    showAlert = true
//                    
//                    // Clear form
//                    leaveViewModel.briefReason = ""
//                    leaveViewModel.category = ""
//                    leaveViewModel.shiftType = .defaultValue
//                    leaveViewModel.startDate = Date.now
//                    leaveViewModel.endDate = Date.now
//                }
//            }
            .onChange(of: leaveViewModel.isPostSuccess) { oldValue, newValue in
                if newValue  {
                    isSuccess = true
                    alertTitle = "Successfully"
                    alertMessage = "Your leave request has been created."
                    showAlert = true
                    
                    
                    // Clear form
                    leaveViewModel.briefReason = ""
                    leaveViewModel.category = ""
                    leaveViewModel.shiftType = .defaultValue
                    leaveViewModel.startDate = Date.now
                    leaveViewModel.endDate = Date.now
                    
                    // Reset the success flag
                    leaveViewModel.resetPostSuccess()
                }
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
    
}

