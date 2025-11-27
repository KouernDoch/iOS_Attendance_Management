//
//  PermissionRequestView.swift
//  RDA
//
//  Created by Eang Kimlong on 10/15/25.
//


import SwiftUI
import Foundation

enum ShiftType: String, Codable, CaseIterable {
    case morning = "MORNING"
    case afternoon = "AFTERNOON"
    case fullday = "FULL_DAY"
    case defaultValue
    
}
enum CategoryType : String, CaseIterable {
    case Late
    case GoOutside
    case LeaveEarly
}

struct PermissionRequestView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) private var dismiss
    
    @State private var isRotated = false
    @State private var showPopup = false
    @State private var showDatePicker = false
   
    @State private var showTimePicker = false
    
    @State private var isTicked = false
    @State private var isSelectedTime: Bool = false
    
    var briefReasonPlaceholder = "eg., Dear teacher I would to ask for a short break"
    var timeLabel: String {
        switch permissionViewModel.category {
        case "":
            return "Time"
        case "Late":
            return "Check-in Time"
        case "Leave Early":
            return "Leave Time"
        case "Go outside":
            return "Arrived Time"
        default:
            return "00:00"
        }
    }
    
    @State private var showAlert = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""
    @State private var isSuccess = false

    @ObservedObject var permissionViewModel: PermissionViewModel
    @StateObject private var alert = NativeAlertManager.shared
    var body: some View {
        GeometryReader{ geo in
            ScrollView(showsIndicators: false){
                VStack(spacing: 15){
                    CustomHeaderRequest(title: "Permission Request", caption: "Submit a request to access your location", warning: "10", permission: "0")
                    VStack(alignment: .leading){
                        Text(languageManager.localizedString(forKey: "Category"))
                            .foregroundStyle(.blac)
                        CategorySelectionPopup(selectedCategory: $permissionViewModel.category, geometry: geo, typeRequest: "Permission")
                    }
                    VStack(alignment: .leading){
                        CalendaLabel(label: "Date", selectedDate: $permissionViewModel.selectedDate, showDatePicker: $showDatePicker)
                        if !permissionViewModel.isValidDate(permissionViewModel.selectedDate) {
                            Text("Permission in Morning Must Be Today")
                                .foregroundColor(.red)
                                .font(.caption)
                        }
                    }
                    .popover(isPresented: $showDatePicker, attachmentAnchor: .point(.bottom)) {
                        VStack{
                            DatePickerPopup(
                                isPresented: $showDatePicker,
                                selectedDate: $permissionViewModel.selectedDate
                            )
                        }
                        .frame(minWidth: 300)
                        .presentationCompactAdaptation(.popover)
                    }
                    VStack{
                        TimePickerLabel(labelName: timeLabel, selectedCheckInTime: $permissionViewModel.selectedCheckInTime, isSelectedTime: $isSelectedTime, showTimePicker: $showTimePicker)
                       
                        if permissionViewModel.shiftType == .morning &&
                            !permissionViewModel.isValidTimeMorning(permissionViewModel.selectedCheckInTime) {
                            Text("Permission in Morning Must Be 2 hours Before 12 PM")
                                .foregroundColor(.red)
                                .font(.caption)
                        }
                                        
                        if permissionViewModel.shiftType == .afternoon &&
                            !permissionViewModel.isValidTimeAfterNoon(permissionViewModel.selectedCheckInTime) {
                            Text("Permission in Afternoon Must Be 2 hours Before 5 PM")
                                .foregroundColor(.red)
                                .font(.caption)
                        }
                        
                    }
                    .popover(isPresented: $showTimePicker, attachmentAnchor: .point(.top)) {
                        VStack{
                            TimePickerPopup(
                                isPresented: $showTimePicker,
                                selectedTime: $permissionViewModel.selectedCheckInTime,
                                isSelectedTime: $isSelectedTime
                            )
                        }
                        .frame(minWidth: 300)
                        .presentationCompactAdaptation(.popover)
                    }
                    VStack(alignment: .leading){
                        Text(languageManager.localizedString(forKey: "Shift"))
                        HStack(spacing: 70) {
                            TickLabelView(shiftType: $permissionViewModel.shiftType, label: ShiftType.morning)
                            TickLabelView(shiftType: $permissionViewModel.shiftType, label: ShiftType.afternoon)
                            VStack{
                                
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                    VStack{
                        
                    }
                    TextEditField(label: "Brief Reason", briefReasonPlaceholder: briefReasonPlaceholder, briefReason: $permissionViewModel.briefReason)
                    Spacer()
                    
                    CustomSubmitRequestButton(iconUrl: "paperplane.fill", title: "Submit Request", isFormValid: permissionViewModel.isFormValid(), isLoading: permissionViewModel.isPostSuccess){
                        let permissionRequest = PermissionRequest(
                            requestDate: permissionViewModel.selectedDate.toYMD(),
                            requestTime: permissionViewModel.selectedCheckInTime.toRequestTimeString(),
                            reason: permissionViewModel.briefReason
                        )
//
                        permissionViewModel.postRequestPermission(categoryType: permissionViewModel.category, shiftType: permissionViewModel.shiftType, permissionRequest: permissionRequest
                        )
                        
                    }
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
                .onAppear{
                }
            }
//            .onReceive(permissionViewModel.$permissionDetailResponse) { response in
//                if response?.status == "CREATED" {
//                    isSuccess = true
//                    alertTitle = "Create Leave Request"
//                    alertMessage = "your leave request have been created."
//                    showAlert = true
//                    
//                    // Clear form
//                    isSuccess = true
//                    alertTitle = "Successfully"
//                    alertMessage = "your permission request have been created."
//                    showAlert = true
//                    
//                    permissionViewModel.selectedDate = Date()
//                    permissionViewModel.selectedCheckInTime = Date()
//                    permissionViewModel.briefReason = ""
//                    permissionViewModel.category = ""
//                    permissionViewModel.shiftType = .defaultValue
//                }
//            }
            .onChange(of: permissionViewModel.isPostSuccess) { oldValue, newValue in
                if newValue {
                    isSuccess = true
                    alertTitle = "Successfully"
                    alertMessage = "your permission request have been created."
                    showAlert = true
                    
                    
                    // Clear form
                    permissionViewModel.selectedDate = Date()
                    permissionViewModel.selectedCheckInTime = Date()
                    permissionViewModel.briefReason = ""
                    permissionViewModel.category = ""
                    permissionViewModel.shiftType = .defaultValue
                    
                    // Reset the success flag
                    permissionViewModel.isPostSuccess = false
                }
            }
            .onReceive(permissionViewModel.$errorResponse) { errorResp in
                guard let errorResp = errorResp else { return }
                isSuccess = false
                alertTitle = "Error"
                alertMessage = errorResp.errors.errorMessage
                showAlert = true
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    permissionViewModel.errorResponse = nil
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

#Preview {
    NavigationView{
        PermissionRequestView(permissionViewModel: PermissionViewModel())
            .environmentObject(LanguageManager.shared)
            //.environmentObject(MockDataViewModel.shared)
    }
}
