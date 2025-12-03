import SwiftUI

enum SelectFilterRoleUser : String, CaseIterable {
    case student
    case staff
}

struct LeaveRequestButtonSheet: View {
    
    @State private var showPickerLeft = false
    @State private var showPickerRight = false
    @State private var showMenu = false
    @State private var selectMenu: String = ""
    
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    @EnvironmentObject var languageManager: LanguageManager
    @State var selectFilterRole: SelectFilterRole? = .student
    @Environment(\.dismiss) var dismiss
    
   
    
    @ObservedObject var adminLeaveViewModel: AdminLeaveRequestViewModel
    var geometry: GeometryProxy
    
    
    private func resetRole() {
        adminLeaveViewModel.selectedRole = nil
        selectMenu = ""
        //adminLeaveViewModel.selectedShiftType = .defaultValue
    }
    
    private func resetDateRange() {
        adminLeaveViewModel.selectedStartDate = nil
        adminLeaveViewModel.selectedEndDate = nil
        showPickerLeft = false
        showPickerRight = false
    }
    
    private func resetDepartment() {
        selectMenu = ""
    }
    
    private func resetStatus() {
        adminLeaveViewModel.selectedShiftType = .defaultValue
    }
    
    private func resetAll() {
        adminLeaveViewModel.selectedRole = nil
        selectMenu = ""
        adminLeaveViewModel.selectedShiftType = .defaultValue
        adminLeaveViewModel.selectedStartDate = nil
        adminLeaveViewModel.selectedEndDate = nil
        showPickerLeft = false
        showPickerRight = false
    }
    
    var body: some View {
        VStack(alignment: .leading) {
            Text(languageManager.localizedString(forKey: "Filter by"))
                .foregroundColor(colorScheme == .light ? Color.black.opacity(0.8) : Color.white)
                .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.04))
                .padding(.bottom, 10)
                        
            HStack{
                Text(languageManager.localizedString(forKey: "role_of_user"))
                    .font(.custom(languageManager.getFont(), size: geometry.size.width*0.04))
                    .fontWeight(.medium)
                    .padding(.bottom,4)
                Spacer()
            }
            
            HStack{
    
                Button(action : {
                    adminLeaveViewModel.selectedRole = .student
                    
                }){
                    if adminLeaveViewModel.selectedRole == .student{
                        Image(systemName: "checkmark")
                    }
                    Text(languageManager.localizedString(forKey: "student"))
                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.04))
                        .foregroundColor( adminLeaveViewModel.selectedRole == .student ? Color.prime : Color.black)
                        .frame(maxWidth: .infinity)
                        .background(Color.white)
                }
                .padding(14)
                .frame(maxWidth: .infinity)
                .background(Color.white)
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: geometry.size.width*0.03)
                        .stroke(adminLeaveViewModel.selectedRole == .student ? Color.blue : Color.gray.opacity(0.4), lineWidth: adminLeaveViewModel.selectedRole == .student ? 1 : 0.5)
                )
                
                Spacer()
                
                Button(action : {
                    adminLeaveViewModel.selectedRole = .staff
                }){
                    if adminLeaveViewModel.selectedRole == .staff {
                        Image(systemName: "checkmark")
                    }
                    Text(languageManager.localizedString(forKey: "staff"))
                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.04))
                        .foregroundColor(adminLeaveViewModel.selectedRole == .staff ? Color.prime : Color.black)
                        .frame(maxWidth: .infinity)
                        .background(Color.white)
                }
                .padding(14)
                .frame(maxWidth: .infinity)
                .background(Color.white)
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: geometry.size.width*0.03)
                        .stroke(adminLeaveViewModel.selectedRole == .staff ? Color.blue : Color.gray.opacity(0.4), lineWidth: adminLeaveViewModel.selectedRole == .staff ? 1 : 0.5)
                )            }
            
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
                        Text(adminLeaveViewModel.selectedStartDate?.toDateString() ?? languageManager.localizedString(forKey: "please_select_date"))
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
                                get: { adminLeaveViewModel.selectedStartDate ?? Date() },
                                set: { adminLeaveViewModel.selectedStartDate = $0 }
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
                
                // End Date Picker
                Button(action: {
                    showPickerRight.toggle()
                    showPickerLeft = false
                }) {
                    HStack {
                        Text(adminLeaveViewModel.selectedEndDate?.toDateString() ?? languageManager.localizedString(forKey: "please_select_date"))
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
                .popover(isPresented: $showPickerRight, attachmentAnchor: .point(.top)) {
                    VStack {
                        Text(languageManager.localizedString(forKey: "select_date"))
                            .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.042))
                            .fontWeight(.bold)
                            .padding(.top)
                        
                        DatePicker(
                            "",
                            selection: Binding(
                                get: { adminLeaveViewModel.selectedEndDate ?? Date() },
                                set: { adminLeaveViewModel.selectedEndDate = $0 }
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
                Text(languageManager.localizedString(forKey: "shift_type"))
                    .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.04))
                    .fontWeight(.medium)
                    .padding(.bottom, 4)
                    .padding(.top, 10)
                
                Menu {
                    Button("----") {
                        adminLeaveViewModel.selectedShiftType = .defaultValue
                    }
                    Button("Morning") {
                        adminLeaveViewModel.selectedShiftType = .morning
                    }
                    Button("Afternoon") {
                        adminLeaveViewModel.selectedShiftType = .afternoon
                    }
                    Button("Full Day") {
                        adminLeaveViewModel.selectedShiftType = .fullday
                    }
                } label: {
                    HStack {
                        Text((adminLeaveViewModel.selectedShiftType?.rawValue.isEmpty ?? true) ? languageManager.localizedString(forKey: "select_status") : (adminLeaveViewModel.selectedShiftType?.rawValue ?? ""))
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
                    adminLeaveViewModel.getAllRequestLeave(roleType: (adminLeaveViewModel.selectedRole?.rawValue.uppercased() ?? ""), startDate: adminLeaveViewModel.selectedStartDate?.toRequestDateStringFormat(), endDate: adminLeaveViewModel.selectedEndDate?.toRequestDateStringFormat(),classId: nil , shiftType: adminLeaveViewModel.selectedShiftType?.rawValue.uppercased())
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

//#Preview {
//    GeometryReader { geometry in
//        LeaveRequestButtonSheet(
//            selectedRole: .constant(""),
//            selectedStartDate: .constant(Date()),
//            selectedEndDate: .constant(Date()),
//            selectedClassId: .constant(""),
//            selectedShiftType: .constant(ShiftType.afternoon),
//            geometry: geometry
//        )
//    }
//    .environmentObject(LanguageManager.shared)
//}
