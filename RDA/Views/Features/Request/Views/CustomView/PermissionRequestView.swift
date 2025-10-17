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
    case night
    case defaultValue
}

struct PermissionRequestView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) private var dismiss
    @State private var category : String = "Late Check-In"
    @State private var isRotated = false
    @State private var showPopup = false
    @State private var showDatePicker = false
    @State private var selectedDate = Date()
    @State private var showTimePicker = false
    @State private var selectedCheckInTime = Date()
    @State private var isTicked = false
    @State private var shiftType: ShiftType = .defaultValue
    @State private var briefReason : String = ""
    var briefReasonPlaceholder = "eg., Dear teacher I would to ask for a short break"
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
                Text(languageManager.localizedString(forKey: "Permission Request"))
                Text(languageManager.localizedString(forKey: "Submit a request to access your location"))
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption1).pointSize))
                    .foregroundStyle(.gra)
            }
            HStack(alignment: .top, spacing: 13){
                Image(systemName: "exclamationmark.triangle")
                    .foregroundStyle(.warning)
                VStack(alignment: .leading ,spacing: 4){
                    Text(languageManager.localizedString(forKey: "Permission Request"))
                    Group{
                        Text(languageManager.localizedString(forKey: "Used this month: 0"))
                        Text(languageManager.localizedString(forKey: "Remaining before warning: 10"))
                    }
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption1).pointSize))
                        .foregroundStyle(.gra)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(.warning.opacity(0.1))
            .cornerRadius(12)
            .overlay{
                RoundedRectangle(cornerRadius: 12)
                    .stroke(.warning.opacity(0.8), style: StrokeStyle(lineWidth: 1))
            }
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
                        }
                        
                    }
                    
                    .padding()
                    .background(.thinMaterial)
                    .cornerRadius(11)
                    
                }
            }
            
            VStack(alignment: .leading){
                Text(languageManager.localizedString(forKey: "Check-in time"))
                ZStack(alignment: .topTrailing) {
                    HStack{
                        VStack(alignment: .leading, spacing: 2) {
                            Text(selectedCheckInTime.formatted(date: .omitted, time: .shortened))
                                .foregroundStyle(.gra)
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .body).pointSize))
                        }
                        Spacer()
                        Button(action:{
                            withAnimation(.easeInOut(duration: 0.3)) {
                                showTimePicker.toggle()
                            }
                        }){
                            Image(systemName: "timer")
                                .foregroundStyle(.prime)
                        }
                        
                    }
                    
                    .padding()
                    .background(.thinMaterial)
                    .cornerRadius(11)
                    
                }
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
                Image(systemName: "")
                Text(languageManager.localizedString(forKey: "Submit Request"))
            }
            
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
                .offset(x: 100, y: 15)
                
            }
            if showDatePicker {
                DatePickerPopup(
                    isPresented: $showDatePicker,
                    selectedDate: $selectedDate
                )
                .offset(y: 215)
                
            }
            if showTimePicker {
                TimePickerPopup(
                    isPresented: $showTimePicker,
                    selectedTime: $selectedCheckInTime
                )
                .offset(y: 240)
                
            }
        }
    }
}

#Preview {
    PermissionRequestView()
        .environmentObject(LanguageManager.shared)
}
