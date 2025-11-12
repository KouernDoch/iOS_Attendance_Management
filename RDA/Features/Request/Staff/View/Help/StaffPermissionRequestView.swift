//
//  PermissionRequestView.swift
//  RDA
//
//  Created by Eang Kimlong on 10/15/25.
//


import SwiftUI
import Foundation



struct StaffPermissionRequestView: View {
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

    @ObservedObject var permissionViewModel: StaffPermissionViewModel
    
    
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
                        if(!isValidDate(selectedDate)){
                            Text(languageManager.localizedString(forKey: "Must Be Today"))
                                .foregroundStyle(.red)
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption2).pointSize))
                        }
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
                        if (shiftType == .morning){
                            if(!isValidTimeMorning(selectedCheckInTime)){
                                Text(languageManager.localizedString(forKey: "Permission in Morning Must Be  2 hours Before 12 PM"))
                                    .foregroundStyle(.red)
                                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption2).pointSize))
                            }
                        }
                        if(shiftType == .afternoon) {
                            if(!isValidTimeAfterNoon(selectedCheckInTime)){
                                Text(languageManager.localizedString(forKey: "Permission in AfterNoon Must Be  2 hours Before 5 AM"))
                                    .foregroundStyle(.red)
                                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption2).pointSize))
                            }
                        }
                        if(shiftType == .defaultValue){
                            if(!isValidTime(selectedCheckInTime)){
                                Text(languageManager.localizedString(forKey: "Permission in Morning Must Be Before 12 PM 2 hours and in AfterNoon Must Be 2 hours Before 5 AM"))
                                    .foregroundStyle(.red)
                                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption2).pointSize))
                            }
                        }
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
                        let permissionRequest = StaffPermissionRequest(
                            requestDate: selectedDate.toRequestDateString(),
                            requestTime: selectedCheckInTime.toRequestTimeString(),
                                reason: briefReason
                        )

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
    private func isValidDate(_ date: Date) -> Bool {
        let calendar = Calendar.current
        
        let isToday = calendar.isDateInToday(date)
        let weekday = calendar.component(.weekday, from: date)
        let isWeekend = (weekday == 1 || weekday == 7) // 1 = Sunday, 7 = Saturday
        
        return isToday && !isWeekend
    }
    
    private func isValidTime(_ date: Date) -> Bool {
        let calendar = Calendar.current
        let now = Date()
        
        guard date > now else {
            return false
        }
        
        let components = calendar.dateComponents([.hour, .minute], from: date)
        guard let hour = components.hour else {
            return false
        }
        
        
        let isMorningValid = (hour > 10 )
        let isAfternoonValid = (hour > 15 )
        
        return isMorningValid || isAfternoonValid
    }
    
    private func isValidTimeMorning(_ date: Date) -> Bool {
        let calendar = Calendar.current
        let now = Date()
        
        // Must be greater than current time
        guard date > now else {
            return false
        }
        
        let components = calendar.dateComponents([.hour, .minute], from: date)
        guard let hour = components.hour else {
            return false
        }
        
        
        let isMorningValid = (hour > 10 )
        //let isAfternoonValid = (hour >= 15 && hour < 17)
        
        return isMorningValid
    }
    
    private func isValidTimeAfterNoon(_ date: Date) -> Bool {
        let calendar = Calendar.current
        let now = Date()
        
        // Must be greater than current time
        guard date > now else {
            return false
        }
        
        let components = calendar.dateComponents([.hour, .minute], from: date)
        guard let hour = components.hour else {
            return false
        }
        
        
        //let isMorningValid = (hour >= 10 && hour < 12)
        let isAfternoonValid = (hour > 15 )
        
        return isAfternoonValid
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
