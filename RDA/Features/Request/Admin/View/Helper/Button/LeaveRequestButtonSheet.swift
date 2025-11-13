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
    
    @State private var selectedRole: SelectFilterRoleUser?
    @State private var selectedStartDate: Date?
    @State private var selectedEndDate: Date?
    @State private var selectedClassId: String?
    @State private var selectedShiftType: ShiftType?
    
    @ObservedObject var adminLeaveViewModel: AdminLeaveRequestViewModel
    var geometry: GeometryProxy
    
    
    private func resetRole() {
        selectFilterRole = .student
        selectMenu = ""
        selectedShiftType = .defaultValue
    }
    
    private func resetDateRange() {
        selectedStartDate = nil
        selectedEndDate = nil
        showPickerLeft = false
        showPickerRight = false
    }
    
    private func resetDepartment() {
        selectMenu = ""
    }
    
    private func resetStatus() {
        selectedShiftType = .defaultValue
    }
    
    private func resetAll() {
        selectFilterRole = .student
        selectMenu = ""
        selectedShiftType = .defaultValue
        selectedStartDate = nil
        selectedEndDate = nil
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
                //ResetButtonView(geometry: geometry, resetType: .role, onReset: resetRole)
            }
            
            HStack{
    
                Button(action : {
                    selectedRole = .student
                    
                }){
                    if selectedRole == .student{
                        Image(systemName: "checkmark")
                    }
                    Text(languageManager.localizedString(forKey: "student"))
                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.04))
                        .foregroundColor( selectFilterRole == .student ? Color.prime : Color.black)
                        .frame(maxWidth: .infinity)
                        .background(Color.white)
                }
                .padding(14)
                .frame(maxWidth: .infinity)
                .background(Color.white)
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: geometry.size.width*0.03)
                        .stroke(selectedRole == .student ? Color.blue : Color.gray.opacity(0.4), lineWidth: selectFilterRole == .student ? 1 : 0.5)
                )
                
                Spacer()
                
                Button(action : {
                    selectedRole = .staff
                }){
                    if selectedRole == .staff {
                        Image(systemName: "checkmark")
                    }
                    Text(languageManager.localizedString(forKey: "staff"))
                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.04))
                        .foregroundColor(selectFilterRole == .staff ? Color.prime : Color.black)
                        .frame(maxWidth: .infinity)
                        .background(Color.white)
                }
                .frame(maxWidth: .infinity)
                .padding(14)
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: geometry.size.width*0.03)
                        .stroke(selectedRole == .staff ? Color.blue : Color.gray.opacity(0.4), lineWidth: selectFilterRole == .staff ? 1 : 0.5)
                )
            }
            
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
                        Text(selectedStartDate?.formattedWithDash ?? languageManager.localizedString(forKey: "please_select_date"))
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
                                get: { selectedStartDate ?? Date() },
                                set: { selectedStartDate = $0 }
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
                        Text(selectedEndDate?.formattedWithDash ?? languageManager.localizedString(forKey: "please_select_date"))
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
                                get: { selectedEndDate ?? Date() },
                                set: { selectedEndDate = $0 }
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
                Text(languageManager.localizedString(forKey: "ShiftType"))
                    .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.04))
                    .fontWeight(.medium)
                    .padding(.bottom, 4)
                    .padding(.top, 10)
                
                Menu {
                    Button("----") {
                        selectedShiftType = .defaultValue
                    }
                    Button("Morning") {
                        selectedShiftType = .morning
                    }
                    Button("Afternoon") {  // Fixed typo: "Atfernoon" -> "Afternoon"
                        selectedShiftType = .afternoon
                    }
                    Button("Full Day") {
                        selectedShiftType = .fullday
                    }
                } label: {
                    HStack {
                        Text((selectedShiftType?.rawValue.isEmpty ?? true) ? languageManager.localizedString(forKey: "select_status") : (selectedShiftType?.rawValue ?? ""))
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
                    adminLeaveViewModel.getAllRequestLeave(roleType: (selectedRole?.rawValue.uppercased() ?? ""), startDate: selectedStartDate?.toRequestDateString(), endDate: selectedEndDate?.toRequestDateString(),classId: nil , shiftType: selectedShiftType?.rawValue.uppercased())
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
