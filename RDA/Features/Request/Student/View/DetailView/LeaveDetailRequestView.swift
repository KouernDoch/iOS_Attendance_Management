//
//  LeaveDetailRequestView.swift
//  RDA
//
//  Created by Eang Kimlong on 10/16/25.
//

import SwiftUI

struct LeaveDetailRequestView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) private var dismiss
    
    var requestDetailType = "Overtime"
    var reasonType: String = "Reason For Leave"
    var role: UserRoles
    
    @State private var showPicker = false
    @State private var isEdit = false
    @State private var isDelete = false
    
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
    

    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 20) {
                VStack(spacing: 18) {
                    CustomToolBarProfile(userRoles: .constant(.student), geometry: geometry)
                    Divider()
                    VStack(alignment:.leading, spacing: 20){
                        Text(languageManager.localizedString(forKey: "Request Information"))
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                            .foregroundStyle(.prime)
                        
                        if isEdit{
                            HStack{
                                CalendaLabel( label: "Start Date", selectedDate: $selectedStartDate, showDatePicker: $showStartDatePicker)
                                CalendaLabel( label: "End Date", selectedDate: $selectedEndDate, showDatePicker: $showEndDatePicker)
                            }
                        } else {
                            HStack{
                                DateView(label: "Start Date", selectedDate: "Apr 27, 2026")
                                DateView(label: "End Date", selectedDate: "Apr 27, 2026")
                            }
                        }
                        
                        HStack{
                            DurationLabel(duration: "10 days", isViewOnly: true)
                        }
                        HStack{
                            FieldView(labelName: "Shift", text: "Morning")
                        }
                        HStack{
                            TextEditField(label: reasonType, briefReasonPlaceholder: "I am sick", briefReason: .constant(""), isViewOnly: true, height: 90)
                        }
                    }
                    .padding()
                    .padding(.top, 25)
                    .background(.whi)
                    .cornerRadius(15)
                    
                    Spacer()
                }
                .padding()
            }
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
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "chevron.backward")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(.black)
                            .padding(8)
                            .background(Color.clear)
                    }
                }
                
                ToolbarItem(placement: .principal) {
                    Text("Leave Detail")
                        .font(.headline)
                        .foregroundStyle(.black)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    VStack{
                        Button(action: {
                            showPicker.toggle()
                        }) {
                            Image(systemName: "ellipsis")
                                .font(.system(size: 18))
                                .foregroundStyle(.black)
                                .padding(8)
                                .background(.clear)
                                .rotationEffect(Angle.degrees(90))
                                .background(Color.clear)
                        }
                    }
                    .popover(isPresented: $showPicker, attachmentAnchor: .point(.bottom)) {
                        VStack(spacing: 15) {
                            Button(action:{
                                isEdit = true
                                isDelete = false
                                showPicker = false
                            }){
                                HStack{
                                    Image(systemName: "pencil.and.list.clipboard")
                                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                        .foregroundStyle(.prime)
                                    Text(languageManager.localizedString(forKey: "Edit"))
                                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                        .foregroundStyle(.blac)
                                    Spacer()
                                }
                            }
                            Button(action:{
                                isEdit = false
                                isDelete = true
                                showPicker = false
                            }){
                                HStack{
                                    Image(systemName: "trash")
                                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                        .foregroundStyle(.error)
                                    Text(languageManager.localizedString(forKey: "Delete"))
                                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                        .foregroundStyle(.blac)
                                    Spacer()
                                }
                            }
                        }
                        .padding(.leading, 20)
                        .padding()
                        .frame(minWidth: 180)
                        .presentationCompactAdaptation(.popover)
                    }
                }
            }
        }
    }
}

#Preview {
    NavigationStack{
        LeaveDetailRequestView(role: UserRoles.admin)
            .environmentObject(LanguageManager.shared)
    }
}
