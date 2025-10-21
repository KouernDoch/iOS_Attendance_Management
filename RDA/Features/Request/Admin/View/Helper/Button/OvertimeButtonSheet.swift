//
//  PermissionOvertimeButtonSheet.swift
//  RDA
//
//  Created by Eang Kimlong on 10/21/25.
//

import SwiftUI
struct OvertimeButtonSheet : View {
    
    @State private var selectFilterDateLeft: Date? = nil
    @State private var selectFilterDateRight: Date? = nil
    @State private var showPickerLeft = false
    @State private var showPickerRight = false
    @State private var showMenu = false
    @State private var selectMenu = ""
    @State private var selectedClass = ""
    @State private var selectedInstructor = ""
    @State private var selectedStatus = ""
    @State private var selectedDateType = ""
    
    @Environment(\.colorScheme) var colorScheme : ColorScheme
    @EnvironmentObject var languageManager : LanguageManager
    @State var selectFilterRole : SelectFilterRole? = .student
    @Environment(\.dismiss) var dismiss
    
    var geometry : GeometryProxy
    private func resetRole() {
        selectFilterRole = .student
        selectMenu = ""
        selectedClass = ""
        selectedInstructor = ""
        selectedStatus = ""
    }
    
    private func resetDateRange() {
        selectFilterDateLeft = nil
        selectFilterDateRight = nil
        showPickerLeft = false
        showPickerRight = false
    }
    
    private func resetDepartment() {
        selectMenu = ""
        selectedClass = ""
        selectedInstructor = ""
    }
    
    private func resetStatus() {
        selectedStatus = ""
    }
    
    private func resetAll() {
        selectFilterRole = .student
        selectMenu = ""
        selectedClass = ""
        selectedInstructor = ""
        selectedStatus = ""
        selectFilterDateLeft = nil
        selectFilterDateRight = nil
        showPickerLeft = false
        showPickerRight = false
    }
    
    var body: some View {
        VStack(alignment: .leading){
            Text(languageManager.localizedString(forKey: "Filter by"))
                .foregroundColor(colorScheme == .light ? Color.black.opacity(0.8) : Color.white)
                .font(.custom(languageManager.getFont(), size: geometry.size.width*0.04))
//                .padding(.top,10)
                .padding(.bottom, 10)
                        
            HStack{
                Text(languageManager.localizedString(forKey: "date_range"))
                    .font(.custom(languageManager.getFont(), size: geometry.size.width*0.04))
                    .fontWeight(.medium)
                    .padding(.bottom,4)
                    .padding(.top,10)
                Spacer()
                ResetButtonView(geometry: geometry, resetType: .dateRange, onReset: resetDateRange)
            }
            
            HStack{
                Button(action : {
                    showPickerLeft.toggle()
                    showPickerRight = false
                }){
                    HStack{
                        Text(selectFilterDateLeft?.formattedWithDash ?? languageManager.localizedString(forKey: "please_select_date"))
                            .font(.custom(languageManager.getFont(), size: geometry.size.width*0.042))
                            .fontWeight(.medium)
                            .foregroundColor(colorScheme == .light ? Color.black.opacity(0.56) : Color.white.opacity(0.56) )
                        Spacer()
                        
                        Rectangle()
                            .fill(Color.gray.opacity(0.1))
                            .frame(width: geometry.size.width*0.1, height: geometry.size.height*0.05)
                            .cornerRadius(8, corners: .allCorners)
                            .overlay(
                                Image("calendar")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: geometry.size.width*0.04)
                            )
                    }
                }
                .padding(10)
                .frame(maxWidth: .infinity)
                .background(Color.gray.opacity(0.05))
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: geometry.size.width*0.03)
                        .stroke(Color.gray.opacity(0.4), lineWidth:0.5)
                )
                .popover(isPresented: $showPickerLeft, attachmentAnchor: .point(.bottom)) {
                    VStack {
                        Text(languageManager.localizedString(forKey: "select_start_date"))
                            .font(.custom(languageManager.getFont(), size: geometry.size.width*0.042))
                            .fontWeight(.bold)
                            .padding(.top)
                        
                        DatePicker(
                            "",
                            selection: Binding(
                                get: { selectFilterDateLeft ?? Date() },
                                set: { selectFilterDateLeft = $0 }
                            ),
                            displayedComponents: .date
                        )
                        .datePickerStyle(.graphical)
                        .labelsHidden()
                        .padding()
                    }
                    .frame(minWidth: 300, minHeight: 400)
                    .presentationCompactAdaptation(.popover)
                }
                
                
                Button(action : {
                    withAnimation{
                        showPickerRight.toggle()
                        showPickerLeft = false
                    }
                }){
                    HStack{
                        
                        
                        Text(selectFilterDateRight?.formattedWithDash ?? languageManager.localizedString(forKey: "please_select_date"))
                            .font(.custom(languageManager.getFont(), size: geometry.size.width*0.042))
                            .fontWeight(.medium)
                            .foregroundColor(colorScheme == .light ? Color.black.opacity(0.56) : Color.white.opacity(0.56) )
                        
                        Spacer()
                        
                        Rectangle()
                            .fill(Color.gray.opacity(0.1))
                            .frame(width: geometry.size.width*0.1, height: geometry.size.height*0.05)
                            .cornerRadius(8, corners: .allCorners)
                            .overlay(
                                Image("calendar")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: geometry.size.width*0.04)
                                    .foregroundColor(colorScheme == .light ? Color.black.opacity(0.56) : Color.white.opacity(0.56))
                            )
                    }
                }
                .padding(10)
                .frame(maxWidth: .infinity)
                .background(Color.gray.opacity(0.05))
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: geometry.size.width*0.03)
                        .stroke(Color.gray.opacity(0.4), lineWidth: 0.5)
                )
                .popover(isPresented: $showPickerRight, attachmentAnchor: .point(.bottom)) {
                    VStack {
                        Text(languageManager.localizedString(forKey: "select_end_date"))
                            .font(.custom(languageManager.getFont(), size: geometry.size.width*0.042))
                            .fontWeight(.bold)
                            .padding(.top)
                        
                        DatePicker(
                            "",
                            selection: Binding(
                                get: { selectFilterDateRight ?? Date() },
                                set: { selectFilterDateRight = $0 }
                            ),
                            displayedComponents: .date
                        )
                        .datePickerStyle(.graphical)
                        .labelsHidden()
                        .padding()
                    }
                    .frame(minWidth: 300, minHeight: 400)
                    .presentationCompactAdaptation(.popover)
                }
                
                
            }
            
            HStack{
                VStack(alignment: .leading){
                    Text(languageManager.localizedString(forKey: "status"))
                            .font(.custom(languageManager.getFont(), size: geometry.size.width*0.04))
                            .fontWeight(.medium)
                            .padding(.bottom,4)
                            .padding(.top,10)
                    Menu {
                         Button("Approved") {
                             selectedStatus = "Approved"
                         }
                         Button("Rejected") {
                             selectedStatus = "Rejected"
                         }
                     } label: {
                         HStack{
                             Text(selectedStatus.isEmpty ? languageManager.localizedString(forKey: "select_status") : selectedStatus)
                                 .font(.custom(languageManager.getFont(), size: geometry.size.width*0.042))
                                 .fontWeight(.medium)
                                 .foregroundColor(colorScheme == .light ? Color.black.opacity(0.56) : Color.white.opacity(0.56))

                             Spacer()


                             Rectangle()
                                 .fill(colorScheme == .light ? Color.white.opacity(0.1) : Color.gray.opacity(0.1))
                                 .frame(width: geometry.size.width*0.1, height: geometry.size.height*0.05)
                                 .cornerRadius(8, corners: .allCorners)
                                 .overlay(
                                     Image(systemName: "chevron.down")
                                         .resizable()
                                         .scaledToFit()
                                         .frame(width: geometry.size.width*0.04)
                                         .foregroundColor(colorScheme == .light ? Color.black.opacity(0.5) : Color.white.opacity(0.5))
                                )
                         }
                     }
                     .padding(10)
                     .frame(maxWidth: .infinity)
                     .background(Color.gray.opacity(0.05))
                     .cornerRadius(10)
                     .overlay(
                         RoundedRectangle(cornerRadius: geometry.size.width*0.03)
                            .stroke(colorScheme == .light ? Color.gray.opacity(0.4) : Color.white.opacity(0.6) , lineWidth: 0.5)
                     )
                }
                
                VStack(alignment: .leading){
                    Text(languageManager.localizedString(forKey: "Date type"))
                            .font(.custom(languageManager.getFont(), size: geometry.size.width*0.04))
                            .fontWeight(.medium)
                            .padding(.bottom,4)
                            .padding(.top,10)
                    Menu {
                         Button("Weekend") {
                             selectedDateType = "Weekend"
                         }
                         Button("Week Day") {
                             selectedDateType = "Week Day"
                         }
                     } label: {
                         HStack{
                             Text(selectedStatus.isEmpty ? languageManager.localizedString(forKey: "select_date") : selectedDateType)
                                 .font(.custom(languageManager.getFont(), size: geometry.size.width*0.042))
                                 .fontWeight(.medium)
                                 .foregroundColor(colorScheme == .light ? Color.black.opacity(0.56) : Color.white.opacity(0.56))

                             Spacer()


                             Rectangle()
                                 .fill(colorScheme == .light ? Color.white.opacity(0.1) : Color.gray.opacity(0.1))
                                 .frame(width: geometry.size.width*0.1, height: geometry.size.height*0.05)
                                 .cornerRadius(8, corners: .allCorners)
                                 .overlay(
                                     Image(systemName: "chevron.down")
                                         .resizable()
                                         .scaledToFit()
                                         .frame(width: geometry.size.width*0.04)
                                         .foregroundColor(colorScheme == .light ? Color.black.opacity(0.5) : Color.white.opacity(0.5))
                                )
                         }
                     }
                     .padding(10)
                     .frame(maxWidth: .infinity)
                     .background(Color.gray.opacity(0.05))
                     .cornerRadius(10)
                     .overlay(
                         RoundedRectangle(cornerRadius: geometry.size.width*0.03)
                            .stroke(colorScheme == .light ? Color.gray.opacity(0.4) : Color.white.opacity(0.6) , lineWidth: 0.5)
                     )
                }
            }
            
            HStack{
                Button(action : {
                    resetAll()
                }){
                    Text(languageManager.localizedString(forKey: "reset_all"))
                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.04))
                        .foregroundColor(Color.prime)
                        .fontWeight(.medium)
                }
                .padding(14)
                .padding(.vertical, 7)
                .frame(maxWidth: .infinity)
                .background(Color.gra.opacity(0.2))
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: geometry.size.width*0.03)
                        .stroke(colorScheme  == .light ? .clear : Color.white.opacity(0.6))
                )
                
                
                Button(action : {
                    dismiss()
                }){
                    Text(languageManager.localizedString(forKey: "apply_filters"))
                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.04))
                        .foregroundColor(Color.white)
                        .fontWeight(.medium)
                }
                .padding(14)
                .padding(.vertical, 7)
                .frame(maxWidth: .infinity)
                .background(.prime)
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: geometry.size.width*0.03)
                        .stroke(Color.gray.opacity(0.4), lineWidth: 0.5)
                )
                

            }
            .padding(.top, 10)
        }
        .padding()
//        .background(.whi)
    }
}


#Preview {
    GeometryReader { geometry in
        OvertimeButtonSheet(geometry: geometry)
    }
    .environmentObject(LanguageManager.shared)
}
