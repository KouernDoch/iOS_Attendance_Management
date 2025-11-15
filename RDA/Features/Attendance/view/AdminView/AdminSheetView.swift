//
//  AdminSheetView.swift
//  RDA
//
//  Created by sovanara  on 17/10/25.
//

import SwiftUI
extension Date {
    var formattedWithDash: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd-MM-yyyy"
        return formatter.string(from: self)
    }
}

struct AdminSheetView : View {

    
    @StateObject private var adminSheetViewModel = AdminSheetViewModel()
    
    @Environment(\.colorScheme) var colorScheme : ColorScheme
    @EnvironmentObject var languageManager : LanguageManager
    @State var selectFilterRole : SelectFilterRole? = .student
    @Environment(\.dismiss) var dismiss
    

    
    var geometry : GeometryProxy
    
    
    
    private func resetRole() {
        selectFilterRole = .student
        adminSheetViewModel.selectMenu = ""
        adminSheetViewModel.selectedClass = ""
        adminSheetViewModel.selectedInstructor = ""
        adminSheetViewModel.selectedStatus = ""
    }
    
    private func resetDateRange() {
        adminSheetViewModel.selectFilterDateLeft = nil
        adminSheetViewModel.selectFilterDateRight = nil
        adminSheetViewModel.showPickerLeft = false
        adminSheetViewModel.showPickerRight = false
    }
    
    private func resetDepartment() {
        adminSheetViewModel.selectMenu = ""
        adminSheetViewModel.selectedClass = ""
        adminSheetViewModel.selectedInstructor = ""
    }
    
    private func resetStatus() {
        adminSheetViewModel.selectedStatus = ""
    }
    
    private func resetAll() {
        selectFilterRole = .student
        adminSheetViewModel.selectMenu = ""
        adminSheetViewModel.selectedClass = ""
        adminSheetViewModel.selectedInstructor = ""
        adminSheetViewModel.selectedStatus = ""
        adminSheetViewModel.selectFilterDateLeft = nil
        adminSheetViewModel.selectFilterDateRight = nil
        adminSheetViewModel.showPickerLeft = false
        adminSheetViewModel.showPickerRight = false
    }
    
    var body: some View {
        VStack(alignment: .leading){
            Text(languageManager.localizedString(forKey: "filter_by"))
                .foregroundColor(colorScheme == .light ? Color.black.opacity(0.8) : Color.white)
                .font(.custom(languageManager.getFont(), size: geometry.size.width*0.04))
                .padding(.bottom,10)
            
            HStack{
                Text(languageManager.localizedString(forKey: "role_of_user"))
                    .font(.custom(languageManager.getFont(), size: geometry.size.width*0.04))
                    .fontWeight(.medium)
                    .padding(.bottom,4)
                Spacer()
                ResetButtonView(geometry: geometry, resetType: .role, onReset: resetRole)
            }
            
            HStack{
                
                Button(action: {
//                    selectFilterRole = .student
                    Task {
                        await adminSheetViewModel.filterByRole(role : "STUDENT")
                    }
//                    adminSheetViewModel.selectMenu = ""
//                    adminSheetViewModel.selectedClass = ""
//                    adminSheetViewModel.selectedInstructor = ""
                }) {
                    HStack(spacing: 8) {
                        if selectFilterRole == .student {
                            Image(systemName: "checkmark")
                        }
                        Text(languageManager.localizedString(forKey: "student"))
                            .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.04))
                            .foregroundColor(selectFilterRole == .student ? Color.prime : Color.black)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(14)
                    .background(Color.white)
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: geometry.size.width * 0.03)
                            .stroke(selectFilterRole == .student ? Color.blue : Color.gray.opacity(0.4), lineWidth: selectFilterRole == .student ? 1 : 0.5)
                    )
                }

                Spacer()
                
                Button(action: {
                    selectFilterRole = .staff
                    Task {
                        await adminSheetViewModel.filterByRole(role : "STAFF")
                    }
                    
                    adminSheetViewModel.selectMenu = ""
                    adminSheetViewModel.selectedClass = ""
                    adminSheetViewModel.selectedInstructor = ""
                }) {
                    HStack(spacing: 8) {
                        if selectFilterRole == .staff {
                            Image(systemName: "checkmark")
                        }
                        Text(languageManager.localizedString(forKey: "staff"))
                            .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.04))
                            .foregroundColor(selectFilterRole == .staff ? Color.prime : Color.black)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(14)
                    .background(Color.white)
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: geometry.size.width * 0.03)
                            .stroke(selectFilterRole == .staff ? Color.blue : Color.gray.opacity(0.4),
                                    lineWidth: selectFilterRole == .staff ? 1 : 0.5)
                    )
                }
            }
            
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
                    adminSheetViewModel.showPickerLeft.toggle()
                    adminSheetViewModel.showPickerRight = false
                }){
                    HStack{
                        Text(adminSheetViewModel.selectFilterDateLeft?.formattedWithDash ?? languageManager.localizedString(forKey: "please_select_date"))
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
                                    .frame(width: geometry.size.width*0.06)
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
                .popover(isPresented: $adminSheetViewModel.showPickerLeft, attachmentAnchor: .point(.bottom)) {
                    VStack {
                        Text(languageManager.localizedString(forKey: "select_start_date"))
                            .font(.custom(languageManager.getFont(), size: geometry.size.width*0.042))
                            .fontWeight(.bold)
                            .padding(.top)
                        
                        DatePicker(
                            "",
                            selection: Binding(
                                get: { adminSheetViewModel.selectFilterDateLeft ?? Date() },
                                set: { newDate in adminSheetViewModel.selectFilterDateLeft = newDate
                                    adminSheetViewModel.handleAutoEndDateSelection(newStartDate: newDate) }
                            ),
                            in:...Date(),
                            displayedComponents: .date
                        )
                        .datePickerStyle(.graphical)
                        .labelsHidden()
                        .padding()
                    }
                    .frame(minWidth: geometry.size.width*0.9, minHeight: geometry.size.height*0.5)
                    .presentationCompactAdaptation(.popover)
                }
                
                
                Button(action : {
                    withAnimation{
                        adminSheetViewModel.showPickerRight.toggle()
                        adminSheetViewModel.showPickerLeft = false
                    }
                }){
                    HStack{
                        Text(adminSheetViewModel.selectFilterDateRight?.formattedWithDash ?? languageManager.localizedString(forKey: "please_select_date"))
                            .font(.custom(languageManager.getFont(), size: geometry.size.width*0.042))
                            .fontWeight(.medium)
                            .foregroundColor(colorScheme == .light ? Color.black.opacity(0.56) : Color.white.opacity(0.56)
                            )
                        
                        Spacer()
                        
                        Rectangle()
                            .fill(Color.gray.opacity(0.1))
                            .frame(width: geometry.size.width*0.1, height: geometry.size.height*0.05)
                            .cornerRadius(8, corners: .allCorners)
                            .overlay(
                                Image("calendar")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: geometry.size.width*0.06)
                            )
                    }
                }
                .disabled(adminSheetViewModel.selectFilterDateLeft == nil || adminSheetViewModel.startDateIsToday())
                .opacity(adminSheetViewModel.selectFilterDateLeft == nil || adminSheetViewModel.startDateIsToday() ? 0.5 : 1)
                .padding(10)
                .frame(maxWidth: .infinity)
                .background(Color.gray.opacity(0.05))
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: geometry.size.width*0.03)
                        .stroke(Color.gray.opacity(0.4), lineWidth: 0.5)
                    )
                .popover(isPresented: $adminSheetViewModel.showPickerRight, attachmentAnchor: .point(.bottom)) {
                    VStack {
                        Text(languageManager.localizedString(forKey: "select_end_date"))
                            .font(.custom(languageManager.getFont(), size: geometry.size.width*0.042))
                            .fontWeight(.bold)
                            .padding(.top)
                        
                        DatePicker(
                            "",
                            selection: Binding(
                                get: { adminSheetViewModel.selectFilterDateRight ?? Date() },
                                set: { adminSheetViewModel.selectFilterDateRight = $0 }
                            ),
                            in: (adminSheetViewModel.minEndDate())...Date(),
                            displayedComponents: .date
                        )
                        .datePickerStyle(.graphical)
                        .labelsHidden()
                        .padding()
                    }
                    .frame(minWidth: geometry.size.width*0.9, minHeight: geometry.size.height*0.5)
                    .presentationCompactAdaptation(.popover)
                }

                
            }
            HStack{
                Text(languageManager.localizedString(forKey: "department"))
                    .font(.custom(languageManager.getFont(), size: geometry.size.width*0.04))
                    .fontWeight(.medium)
                    .padding(.bottom,4)
                    .padding(.top,10)
                Spacer()
                ResetButtonView(geometry: geometry, resetType: .department, onReset: resetDepartment)
            }
            
             VStack{
                 if selectFilterRole == .student {
                    Menu {
                         Button("Class PVH") {
                             adminSheetViewModel.selectedClass = "Class PVH"
                             adminSheetViewModel.selectMenu = adminSheetViewModel.selectedClass
                         }
                         Button("Class SR") {
                             adminSheetViewModel.selectedClass = "Class SR"
                             adminSheetViewModel.selectMenu = adminSheetViewModel.selectedClass
                         }
                         Button("Class KPS") {
                             adminSheetViewModel.selectedClass = "Class KPS"
                             adminSheetViewModel.selectMenu = adminSheetViewModel.selectedClass
                         }
                         Button("Class PP") {
                             adminSheetViewModel.selectedClass = "Class PP"
                             adminSheetViewModel.selectMenu = adminSheetViewModel.selectedClass
                         }
                     } label: {
                         HStack{
                             Text(adminSheetViewModel.selectMenu.isEmpty ? languageManager.localizedString(forKey: "select_class") : adminSheetViewModel.selectMenu)
                                 .font(.custom(languageManager.getFont(), size: geometry.size.width*0.042))
                                 .fontWeight(.medium)
                                 .foregroundColor(colorScheme == .light ? Color.black.opacity(0.56) : Color.white.opacity(0.56))
                             Spacer()

                             Rectangle()
                                 .fill(Color.gray.opacity(0.1))
                                 .frame(width: geometry.size.width*0.1, height: geometry.size.height*0.05)
                                 .cornerRadius(8, corners: .allCorners)
                                 .overlay(
                                     Image(systemName: "chevron.down")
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
                             .stroke(Color.gray.opacity(0.4), lineWidth:0.5)
                     )
                 } else if selectFilterRole == .staff {
                     Menu {
                         Button("IT Instructor") {
                             adminSheetViewModel.selectedInstructor = "IT Instructor"
                             adminSheetViewModel.selectMenu = adminSheetViewModel.selectedInstructor
                         }
                     } label: {
                         HStack{
                             Text(adminSheetViewModel.selectMenu.isEmpty ? languageManager.localizedString(forKey: "select_department") : adminSheetViewModel.selectMenu)
                                 .foregroundColor(colorScheme == .light ? Color.black.opacity(0.56) : Color.white.opacity(0.56))
                                 .font(.custom(languageManager.getFont(), size: geometry.size.width*0.042))
                                 .fontWeight(.medium)


                             Spacer()

                             Rectangle()
                                 .fill(Color.gray.opacity(0.1))
                                 .frame(width: geometry.size.width*0.1, height: geometry.size.height*0.05)
                                 .cornerRadius(8, corners: .allCorners)
                                 .overlay(
                                     Image(systemName: "chevron.down")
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
                            .stroke(colorScheme == .light ? Color.gray.opacity(0.4) : Color.white.opacity(0.4) , lineWidth: 0.5)
                     )
                 }
                 
             }
            
                HStack{
                Text(languageManager.localizedString(forKey: "status"))
                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.04))
                        .fontWeight(.medium)
                        .padding(.bottom,4)
                        .padding(.top,10)
                    Spacer()
                ResetButtonView(geometry: geometry, resetType: .status, onReset: resetStatus)
            }
            
            Menu {
                 Button("On Time") {
                     adminSheetViewModel.selectedStatus = "On Time"
                 }
                 Button("Late") {
                     adminSheetViewModel.selectedStatus = "Late"
                 }
                 Button("Permission") {
                     adminSheetViewModel.selectedStatus = "Permission"
                 }
                 Button("Miss Check") {
                     adminSheetViewModel.selectedStatus = "Miss Check"
                 }
             } label: {
                 HStack{
                     Text(adminSheetViewModel.selectedStatus.isEmpty ? languageManager.localizedString(forKey: "select_status") : adminSheetViewModel.selectedStatus)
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
                
                Spacer()
                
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
    

    }
}

enum SelectFilterRole {
    case staff, student
}

enum ValidationState {
    case valid, invalid(message : String)
}


#Preview {
    GeometryReader { geometry in
        AdminSheetView(geometry: geometry)
    }
    .environmentObject(LanguageManager.shared)
}
