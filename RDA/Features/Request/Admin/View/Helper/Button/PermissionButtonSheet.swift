//
//  ButtonSheet.swift
//  RDA
//
//  Created by Eang Kimlong on 10/20/25.
//

import SwiftUI

struct PermissionButtonSheet : View {
    @State private var showPickerLeft = false
    @State private var showPickerRight = false
    @State private var showMenu = false
    @State private var selectMenu: String = ""
    
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    @EnvironmentObject var languageManager: LanguageManager
    @State var selectFilterRole: SelectFilterRole? = .student
    @Environment(\.dismiss) var dismiss
    
    
    @ObservedObject var permissionViewModel: AdminPermissionViewModel
    var geometry: GeometryProxy
    
    
    private func resetRole() {
        permissionViewModel.selectedRole = .student
        selectMenu = ""
        
    }
    
    private func resetDateRange() {
        permissionViewModel.selectedStartDate = nil
        
        showPickerLeft = false
        showPickerRight = false
    }
    
    private func resetDepartment() {
        selectMenu = ""
    }
    
    private func resetStatus() {
       
    }
    
    private func resetAll() {
        permissionViewModel.selectedRole = .student
        selectMenu = ""
        permissionViewModel.selectedStartDate = nil
        showPickerLeft = false
        showPickerRight = false
    }
    
    var body: some View {
        VStack(alignment: .leading) {
            Text(languageManager.localizedString(forKey: "Filter by"))
                .foregroundColor(colorScheme == .light ? Color.black.opacity(0.8) : Color.white)
                .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.04))
                .padding(.bottom, 10)
//                        
//            HStack{
//                Text(languageManager.localizedString(forKey: "role_of_user"))
//                    .font(.custom(languageManager.getFont(), size: geometry.size.width*0.04))
//                    .fontWeight(.medium)
//                    .padding(.bottom,4)
//                Spacer()
//                //ResetButtonView(geometry: geometry, resetType: .role, onReset: resetRole)
//            }
            
//            HStack{
//    
//                Button(action : {
//                    permissionViewModel.selectedRole = .student
//                    
//                }){
//                    if permissionViewModel.selectedRole == .student{
//                        Image(systemName: "checkmark")
//                    }
//                    Text(languageManager.localizedString(forKey: "student"))
//                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.04))
//                        .foregroundColor( permissionViewModel.selectedRole == .student ? Color.prime : Color.black)
//                        .frame(maxWidth: .infinity)
//                        .background(Color.white)
//                }
//                .padding(14)
//                .frame(maxWidth: .infinity)
//                .background(Color.white)
//                .cornerRadius(10)
//                .overlay(
//                    RoundedRectangle(cornerRadius: geometry.size.width*0.03)
//                        .stroke(permissionViewModel.selectedRole == .student ? Color.blue : Color.gray.opacity(0.4), lineWidth: permissionViewModel.selectedRole == .student ? 1 : 0.5)
//                )
//                
//                Spacer()
//                
//                Button(action : {
//                    permissionViewModel.selectedRole = .staff
//                }){
//                    if permissionViewModel.selectedRole == .staff {
//                        Image(systemName: "checkmark")
//                    }
//                    Text(languageManager.localizedString(forKey: "staff"))
//                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.04))
//                        .foregroundColor(permissionViewModel.selectedRole == .staff ? Color.prime : Color.black)
//                        .frame(maxWidth: .infinity)
//                        .background(Color.white)
//                }
//                .frame(maxWidth: .infinity)
//                .padding(14)
//                .cornerRadius(10)
//                .overlay(
//                    RoundedRectangle(cornerRadius: geometry.size.width*0.03)
//                        .stroke(permissionViewModel.selectedRole == .staff ? Color.blue : Color.gray.opacity(0.4), lineWidth: permissionViewModel.selectedRole == .staff ? 1 : 0.5)
//                )
//            }
            
            HStack {
                Text(languageManager.localizedString(forKey: "date_range"))
                    .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.04))
                    .fontWeight(.medium)
                    .padding(.bottom, 4)
                    .padding(.top, 10)
                Spacer()
                ResetButtonView(geometry: geometry, resetType: .dateRange, onReset: resetDateRange)
            }
            
            HStack {
                // Start Date Picker
                Button(action: {
                    showPickerLeft.toggle()
                    showPickerRight = false
                }) {
                    HStack {
                        Text(permissionViewModel.selectedStartDate?.toDateString() ?? languageManager.localizedString(forKey: "please_select_date"))
                            .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.042))
                            .fontWeight(.medium)
                            .foregroundColor(colorScheme == .light ? Color.black.opacity(0.56) : Color.white.opacity(0.56))
                        Spacer()
                        
                        Rectangle()
                            .fill(Color.gray.opacity(0.1))
                            .frame(width: geometry.size.width * 0.1, height: geometry.size.height * 0.05)
                            .cornerRadius(8)
                            .overlay(
                                Image("calendar")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: geometry.size.width * 0.04)
                            )
                    }
                }
                .padding(10)
                .frame(maxWidth: .infinity)
                .background(Color.gray.opacity(0.05))
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: geometry.size.width * 0.03)
                        .stroke(Color.gray.opacity(0.4), lineWidth: 0.5)
                )
                .popover(isPresented: $showPickerLeft, attachmentAnchor: .point(.top)) {
                    VStack {
                        Text(languageManager.localizedString(forKey: "select_date"))
                            .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.042))
                            .fontWeight(.bold)
                            .padding(.top)
                        
                        DatePicker(
                            "",
                            selection: Binding(
                                get: { permissionViewModel.selectedStartDate ?? Date() },
                                set: { permissionViewModel.selectedStartDate = $0 }
                            ),
                            displayedComponents: .date
                        )
                        .datePickerStyle(.graphical)
                        .labelsHidden()
                        .padding()
                    }
                    .frame(minWidth: 400, minHeight: 400)
                    .presentationCompactAdaptation(.popover)
                }
                
            }
            
            // Shift Type Selector
            VStack(alignment: .leading) {
                Text(languageManager.localizedString(forKey: "status_type"))
                    .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.04))
                    .fontWeight(.medium)
                    .padding(.bottom, 4)
                    .padding(.top, 10)
                
                Menu {
                   
                    Button("Approved") {
                        permissionViewModel.selectedStatusType = .approved
                    }
                    Button("Rejected") {
                        permissionViewModel.selectedStatusType = .rejected
                    }
                    Button("Pending") {
                        permissionViewModel.selectedStatusType = .pending
                    }
                } label: {
                    HStack {
                        Text((permissionViewModel.selectedStatusType?.rawValue.isEmpty ?? true) ? languageManager.localizedString(forKey: "select_status") : (permissionViewModel.selectedStatusType?.rawValue ?? ""))
                            .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.042))
                            .fontWeight(.medium)
                            .foregroundColor(colorScheme == .light ? Color.black.opacity(0.56) : Color.white.opacity(0.56))
                        
                        Spacer()
                        
                        Rectangle()
                            .fill(colorScheme == .light ? Color.white.opacity(0.1) : Color.gray.opacity(0.1))
                            .frame(width: geometry.size.width * 0.1, height: geometry.size.height * 0.05)
                            .cornerRadius(8)
                            .overlay(
                                Image(systemName: "chevron.down")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: geometry.size.width * 0.04)
                                    .foregroundColor(colorScheme == .light ? Color.black.opacity(0.5) : Color.white.opacity(0.5))
                            )
                    }
                }
                .padding(10)
                .frame(maxWidth: .infinity)
                .background(Color.gray.opacity(0.05))
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: geometry.size.width * 0.03)
                        .stroke(colorScheme == .light ? Color.gray.opacity(0.4) : Color.white.opacity(0.6), lineWidth: 0.5)
                )
            }
            
            VStack(alignment: .leading) {
                Text(languageManager.localizedString(forKey: "category_type"))
                    .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.04))
                    .fontWeight(.medium)
                    .padding(.bottom, 4)
                    .padding(.top, 10)
                
                Menu {
                    Button("Leave Early") {
                        permissionViewModel.selectedCategoryType = "LEAVE_EARLY"
                    }
                    Button("Late") {  // Fixed typo: "Atfernoon" -> "Afternoon"
                        permissionViewModel.selectedCategoryType = "LATE"
                    }
                    Button("Go Outside") {
                        permissionViewModel.selectedCategoryType = "GO_OUTSIDE"
                    }
                } label: {
                    HStack {
                        Text((permissionViewModel.selectedCategoryType.isEmpty) ? languageManager.localizedString(forKey: "select_category") : (permissionViewModel.selectedCategoryType))
                            .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.042))
                            .fontWeight(.medium)
                            .foregroundColor(colorScheme == .light ? Color.black.opacity(0.56) : Color.white.opacity(0.56))
                        
                        Spacer()
                        
                        Rectangle()
                            .fill(colorScheme == .light ? Color.white.opacity(0.1) : Color.gray.opacity(0.1))
                            .frame(width: geometry.size.width * 0.1, height: geometry.size.height * 0.05)
                            .cornerRadius(8)
                            .overlay(
                                Image(systemName: "chevron.down")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: geometry.size.width * 0.04)
                                    .foregroundColor(colorScheme == .light ? Color.black.opacity(0.5) : Color.white.opacity(0.5))
                            )
                    }
                }
                .padding(10)
                .frame(maxWidth: .infinity)
                .background(Color.gray.opacity(0.05))
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: geometry.size.width * 0.03)
                        .stroke(colorScheme == .light ? Color.gray.opacity(0.4) : Color.white.opacity(0.6), lineWidth: 0.5)
                )
            }
            
            // Action Buttons
            HStack {
                Button(action: {
                    resetAll()
                }) {
                    Text(languageManager.localizedString(forKey: "reset_all"))
                        .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.04))
                        .foregroundColor(Color.prime)
                        .fontWeight(.medium)
                }
                .padding(14)
                .padding(.vertical, 7)
                .frame(maxWidth: .infinity)
                .background(Color.gra.opacity(0.2))
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: geometry.size.width * 0.03)
                        .stroke(colorScheme == .light ? .clear : Color.white.opacity(0.6))
                )
                
                Button(action: {
//                    adminLeaveViewModel.getAllRequestLeave(roleType: (selectedRole?.rawValue.uppercased() ?? ""), startDate: selectedStartDate?.toRequestDateString(), endDate: selectedEndDate?.toRequestDateString(),classId: nil , shiftType: selectedShiftType?.rawValue.uppercased())
                    permissionViewModel.getRequestPermission(roleType: (permissionViewModel.selectedRole?.rawValue.uppercased() ?? ""), requestDate: permissionViewModel.selectedStartDate?.toYMD(), statusType: permissionViewModel.selectedStatusType?.rawValue, categoryType: permissionViewModel.selectedCategoryType)
                    dismiss()
                }) {
                    Text(languageManager.localizedString(forKey: "apply_filters"))
                        .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.04))
                        .foregroundColor(Color.white)
                        .fontWeight(.medium)
                }
                .padding(14)
                .padding(.vertical, 7)
                .frame(maxWidth: .infinity)
                .background(.prime)
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: geometry.size.width * 0.03)
                        .stroke(Color.gray.opacity(0.4), lineWidth: 0.5)
                )
            }
            .padding(.top, 10)
        }
        .padding()
    }
}



#Preview {
    GeometryReader { geometry in
        PermissionButtonSheet(permissionViewModel: AdminPermissionViewModel(),geometry: geometry)
    }
    .environmentObject(LanguageManager.shared)
}

