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
    
    @State private var category : String = ""
    @State private var isRotated = false
    @State private var showPopup = false
    @State private var showDatePicker = false
    @State private var selectedDate = Date()
    @State private var showTimePicker = false
    @State private var selectedCheckInTime = Date()
    @State private var isTicked = false
    @State private var shiftType: ShiftType = .defaultValue
    @State private var briefReason : String = ""
    @State private var isSelectedTime: Bool = false
    //@FocusState private var isFocused: Bool = false
    var briefReasonPlaceholder = "eg., Dear teacher I would to ask for a short break"
    var timeLabel: String {
        switch category {
        case "":
            return "Time"
        case "Late Check-In":
            return "Check-in Time"
        case "Leave Early":
            return "Leave Time"
        case "Go outside":
            return "Arrived Time"
        default:
            return "00:00"
        }
    }
//    @EnvironmentObject var mockData: MockDataViewModel
    var mockData = MockDataViewModel.shared
    @ObservedObject var permissionViewModel: PermissionViewModel
    var body: some View {
        GeometryReader{ geo in
            ScrollView(showsIndicators: false){
                VStack(spacing: 15){
                    CustomHeaderRequest(title: "Permission Request", caption: "Submit a request to access your location", warning: "10", permission: "0")
                    VStack(alignment: .leading){
                        Text(languageManager.localizedString(forKey: "Category"))
                            .foregroundStyle(.blac)
                        CategorySelectionPopup(selectedCategory: $category, geometry: geo, typeRequest: "Permission")
                    }
                    VStack(alignment: .leading){
                        CalendaLabel(label: "Date", selectedDate: $selectedDate, showDatePicker: $showDatePicker)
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
                    VStack{
                        TimePickerLabel(labelName: timeLabel, selectedCheckInTime: $selectedCheckInTime, isSelectedTime: $isSelectedTime, showTimePicker: $showTimePicker)
                    }
                    .popover(isPresented: $showTimePicker, attachmentAnchor: .point(.top)) {
                        VStack{
                            TimePickerPopup(
                                isPresented: $showTimePicker,
                                selectedTime: $selectedCheckInTime,
                                isSelectedTime: $isSelectedTime
                            )
                        }
                        .frame(minWidth: 300)
                        .presentationCompactAdaptation(.popover)
                    }
                    VStack(alignment: .leading){
                        Text(languageManager.localizedString(forKey: "Shift"))
                        HStack(spacing: 70) {
                            TickLabelView(shiftType: $shiftType, label: ShiftType.morning)
                            TickLabelView(shiftType: $shiftType, label: ShiftType.afternoon)
                            VStack{
                                
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                    VStack{
                        
                    }
                    TextEditField(label: "Brief Reason", briefReasonPlaceholder: briefReasonPlaceholder, briefReason: $briefReason)
                    Spacer()
                    
                    CustomSubmitRequestButton(iconUrl: "paperplane.fill", title: "Submit Request", isFormValid: isFormatValid()){
                        let permissionRequest = PermissionRequest(
                            requestDate: selectedDate.toRequestDateString(),
                            requestTime: selectedCheckInTime.toRequestTimeString(),
                                reason: briefReason
                        )
//
                        permissionViewModel.postRequestPermission(categoryType: category, shiftType: shiftType, permissionRequest: permissionRequest
                        )
                        dismiss()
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
            .onTapGesture {
                hideKeyboard()
            }
        }
    }
    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: selectedDate)
    }
    private var timeFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter
    }
    private func isFormatValid() -> Bool {
        return !category.isEmpty &&
               !briefReason.isEmpty //&&
//               selectedDate >= Date() &&
//               selectedCheckInTime >= Date()
    }


}

#Preview {
    NavigationView{
        PermissionRequestView(permissionViewModel: PermissionViewModel())
            .environmentObject(LanguageManager.shared)
            //.environmentObject(MockDataViewModel.shared)
    }
}
