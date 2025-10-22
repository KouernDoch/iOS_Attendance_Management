//
//  PermissionRequestView.swift
//  RDA
//
//  Created by Eang Kimlong on 10/15/25.
//


import SwiftUI
import Foundation

enum ShiftType: String, CaseIterable {
    case morning
    case afternoon
    case fullday
    case defaultValue
}
enum CategoryType : String, CaseIterable {
    case CheckInTime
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
    var body: some View {
        GeometryReader{ geo in
            VStack(spacing: 15){
                CustomHeaderRequest(title: "Permission Request", caption: "Submit a request to access your location", warning: "10", permission: "0")
                
                CategorySelectionPopup(selectedCategory: $category, geometry: geo)
                
    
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
                
                VStack(alignment: .leading){
                    Text(languageManager.localizedString(forKey: "Brief Reason"))
                    ZStack(alignment: .topTrailing) {
                        HStack{
                            TextEditor(text: $briefReason)
                                .foregroundStyle(.gray)
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption1).pointSize))
                                .frame(minHeight: 80)
                                .overlay{
                                    VStack {
                                        HStack {
                                            Text(languageManager.localizedString(forKey: briefReason.isEmpty ? briefReasonPlaceholder : briefReason))
                                                .foregroundColor(.gray)
                                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption1).pointSize))
                                            Spacer()
                                        }
                                        Spacer()
                                    }
                                    .padding()
                                    .background(.thinMaterial)
                                    .cornerRadius(11)
                                    .allowsHitTesting(false)
                                }
                            
                        }
                        .background(.thinMaterial)
                        .cornerRadius(11)
                    }
                }
                
                Button(action:{
                    
                }){
                    Image(systemName: "paperplane.fill")
                    Text(languageManager.localizedString(forKey: "Submit Request"))
                    
                        .padding(10)
                }
                .foregroundStyle(.whi)
                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                .bold()
                .frame(maxWidth: .infinity)
                .background(.prime)
                .cornerRadius(10)
                
                Spacer()
            }
            .padding(.top, 0)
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
    }
}

#Preview {
    PermissionRequestView()
        .environmentObject(LanguageManager.shared)
}
