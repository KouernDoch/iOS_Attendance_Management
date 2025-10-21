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
            CustomHeaderRequest(title: "Permission Request", caption: "Submit a request to access your location", warning: "10", permission: "0")
            VStack(alignment: .leading){
                Text(languageManager.localizedString(forKey: "Category"))
                ZStack(alignment: .topTrailing) {
                    HStack{
                        Text(languageManager.localizedString(forKey: category))
                            .foregroundStyle(.gray)
                        Spacer()
                        Button(action:{
                            withAnimation(.easeInOut(duration: 0.3)) {
                                isRotated.toggle()
                                showPopup.toggle()
                            }
                        }){
                            Image(systemName: "control")
                                .foregroundStyle(.gray)
                                .rotationEffect(.degrees(isRotated ? 180 : 0)) // toggle angle
                                .animation(.easeInOut(duration: 0.3), value: isRotated) //  smooth animation

                        }
                        
                    }
                    
                    .padding()
                    .background(.thinMaterial)
                    .cornerRadius(11)
                    
                    
                }
            }
            
            VStack(alignment: .leading){
                Text(languageManager.localizedString(forKey: "Date"))
                ZStack(alignment: .topTrailing) {
                    HStack{
                        VStack(alignment: .leading, spacing: 2) {
                            Text(selectedDate.formatted(.dateTime.month(.abbreviated).day().year()))
                                .foregroundStyle(.gra)
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .body).pointSize))
                        }
                        Spacer()
                        Button(action:{
                            withAnimation(.easeInOut(duration: 0.3)) {
                                showDatePicker.toggle()
                            }
                        }){
                            Image(systemName: "calendar")
                                .foregroundStyle(.prime)
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .body).pointSize))
                        }
                        
                    }
                    
                    .padding()
                    .background(.thinMaterial)
                    .cornerRadius(11)
                    
                }
            }
            
            TimePickerLabel(labelName: timeLabel, selectedCheckInTime: $selectedCheckInTime, isSelectedTime: $isSelectedTime, showTimePicker: $showTimePicker)
            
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
        .overlay(alignment: .center){
            if showPopup {
                CategorySelectionPopup(
                    isPopup: $showPopup,
                    selectedCategory: $category
                )
                .offset(x: 100, y: 5)
                
            }
            if showDatePicker {
                DatePickerPopup(
                    isPresented: $showDatePicker,
                    selectedDate: $selectedDate
                )
                .offset(y: 190)
                
            }
            if showTimePicker {
                TimePickerPopup(
                    isPresented: $showTimePicker,
                    selectedTime: $selectedCheckInTime,
                    isSelectedTime: $isSelectedTime
                )
                .offset(y: 35)
                .zIndex(1)
            }
        }
    }
}

#Preview {
    PermissionRequestView()
        .environmentObject(LanguageManager.shared)
}
