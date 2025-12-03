import SwiftUI

struct AdminSheetView: View {
    @ObservedObject var viewModel: AdminSheetViewModel
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    var geometry: GeometryProxy
    var onApplyFilters: (String?, String?, String?, String?, String?) -> Void
    private func resetRole() {
        viewModel.selectedRole = nil
        viewModel.selectMenu = ""
        viewModel.selectedClass = ""
        viewModel.selectedInstructor = ""
    }
    
    private func resetDateRange() {
        viewModel.selectFilterDateLeft = nil
        viewModel.selectFilterDateRight = nil
        viewModel.showPickerLeft = false
        viewModel.showPickerRight = false
    }
    
    private func resetDepartment() {
        viewModel.selectMenu = ""
        viewModel.selectedClass = ""
        viewModel.selectedClassId = nil
        viewModel.selectedInstructor = ""
    }
    
    private func resetStatus() {
        viewModel.selectedStatus = ""
    }
    
    private func resetAll() {
        viewModel.resetAll()
    }
    
    var body: some View {
        VStack(alignment: .leading) {
            Text(languageManager.localizedString(forKey: "filter_by"))
                .foregroundColor(colorScheme == .light ? Color.black.opacity(0.8) : Color.white)
                .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.04))
                .padding(.bottom, 10)
            
            HStack {
                Text(languageManager.localizedString(forKey: "role_of_user"))
                    .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.04))
                    .fontWeight(.medium)
                    .padding(.bottom, 4)
                Spacer()
                ResetButtonView(geometry: geometry, resetType: .role, onReset: resetRole)
            }
            
            HStack {
                Button(action: {
                    viewModel.selectedRole = .student
                    viewModel.selectMenu = ""
                    viewModel.selectedClass = ""
                    viewModel.selectedInstructor = ""
                }) {
                    HStack(spacing: 8) {
                        if viewModel.selectedRole == .student {
                            Image(systemName: "checkmark")
                        }
                        Text(languageManager.localizedString(forKey: "student"))
                            .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.04))
                            .foregroundColor(colorScheme == .light ? Color.black.opacity(0.56) : Color.white.opacity(0.56))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(14)
                    .background( colorScheme == .dark  ? Color.gra.opacity(0.2) : .white)
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: geometry.size.width * 0.03)
                            .stroke(viewModel.selectedRole == .student ? Color.blue : Color.gray.opacity(0.4),
                                    lineWidth: viewModel.selectedRole == .student ? 1 : 0.5)
                    )
                }
                
                Spacer()
                
                Button(action: {
                    viewModel.selectedRole = .staff
                    viewModel.selectMenu = ""
                    viewModel.selectedClass = ""
                    viewModel.selectedInstructor = ""
                }) {
                    HStack(spacing: 8) {
                        if viewModel.selectedRole == .staff {
                            Image(systemName: "checkmark")
                        }
                        Text(languageManager.localizedString(forKey: "staff"))
                            .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.04))
                            .foregroundColor(colorScheme == .light ? Color.black.opacity(0.56) : Color.white.opacity(0.56))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(14)
                    .background( colorScheme == .dark  ? Color.gra.opacity(0.2) : .white)
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: geometry.size.width * 0.03)
                            .stroke(viewModel.selectedRole == .staff ? Color.blue : Color.gray.opacity(0.4),
                                    lineWidth: viewModel.selectedRole == .staff ? 1 : 0.5)
                    )
                }
            }
            
            // Date Range Filter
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
                    viewModel.showPickerLeft.toggle()
                    viewModel.showPickerRight = false
                }) {
                    HStack {
                        Text(viewModel.selectFilterDateLeft?.toDateString() ??
                             languageManager.localizedString(forKey: "please_select_date"))
                            .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.042))
                            .fontWeight(.medium)
                            .foregroundColor(colorScheme == .light ? Color.black.opacity(0.56) : Color.white.opacity(0.56))
                        Spacer()
                        
                        Rectangle()
                            .fill(Color.gray.opacity(0.1))
                            .frame(width: geometry.size.width * 0.1, height: geometry.size.height * 0.05)
                            .cornerRadius(8, corners: .allCorners)
                            .overlay(
                                Image("calendar")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: geometry.size.width * 0.06)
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
                .popover(isPresented: $viewModel.showPickerLeft, attachmentAnchor: .point(.bottom)) {
                    VStack {
                        Text(languageManager.localizedString(forKey: "select_start_date"))
                            .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.042))
                            .fontWeight(.bold)
                            .padding(.top)
                        
                        DatePicker(
                            "",
                            selection: Binding(
                                get: { viewModel.selectFilterDateLeft ?? Date() },
                                set: { newDate in
                                    viewModel.selectFilterDateLeft = newDate
                                    viewModel.handleAutoEndDateSelection(newStartDate: newDate)
                                }
                            ),
                            in: ...Date(),
                            displayedComponents: .date
                        )
                        .datePickerStyle(.graphical)
                        .labelsHidden()
                        .padding()
                    }
                    .frame(minWidth: geometry.size.width * 0.9, minHeight: geometry.size.height * 0.5)
                    .presentationCompactAdaptation(.popover)
                }
                
                // End Date Picker
                Button(action: {
                    withAnimation {
                        viewModel.showPickerRight.toggle()
                        viewModel.showPickerLeft = false
                    }
                }) {
                    HStack {
                        Text(viewModel.selectFilterDateRight?.toDateString() ??
                             languageManager.localizedString(forKey: "please_select_date"))
                            .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.042))
                            .fontWeight(.medium)
                            .foregroundColor(colorScheme == .light ? Color.black.opacity(0.56) : Color.white.opacity(0.56))
                        
                        Spacer()
                        
                        Rectangle()
                            .fill(Color.gray.opacity(0.1))
                            .frame(width: geometry.size.width * 0.1, height: geometry.size.height * 0.05)
                            .cornerRadius(8, corners: .allCorners)
                            .overlay(
                                Image("calendar")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: geometry.size.width * 0.06)
                            )
                    }
                }
                .disabled(viewModel.selectFilterDateLeft == nil || viewModel.startDateIsToday())
                .opacity(viewModel.selectFilterDateLeft == nil || viewModel.startDateIsToday() ? 0.5 : 1)
                .padding(10)
                .frame(maxWidth: .infinity)
                .background(Color.gray.opacity(0.05))
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: geometry.size.width * 0.03)
                        .stroke(Color.gray.opacity(0.4), lineWidth: 0.5)
                )
                .popover(isPresented: $viewModel.showPickerRight, attachmentAnchor: .point(.bottom)) {
                    VStack {
                        Text(languageManager.localizedString(forKey: "select_end_date"))
                            .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.042))
                            .fontWeight(.bold)
                            .padding(.top)
                        
                        DatePicker(
                            "",
                            selection: Binding(
                                get: { viewModel.selectFilterDateRight ?? Date() },
                                set: { viewModel.selectFilterDateRight = $0 }
                            ),
                            in: (viewModel.minEndDate())...Date(),
                            displayedComponents: .date
                        )
                        .datePickerStyle(.graphical)
                        .labelsHidden()
                        .padding()
                    }
                    .frame(minWidth: geometry.size.width * 0.9, minHeight: geometry.size.height * 0.5)
                    .presentationCompactAdaptation(.popover)
                }
            }
            
            // Department Filter
            HStack {
                Text(viewModel.selectedRole == .student ? languageManager.localizedString(forKey: "class") : languageManager.localizedString(forKey: "department"))
                    .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.04))
                    .fontWeight(.medium)
                    .padding(.bottom, 4)
                    .padding(.top, 10)
                Spacer()
                ResetButtonView(geometry: geometry, resetType: .department, onReset: resetDepartment)
            }
            
            VStack {
                if viewModel.selectedRole == .student {
                    withAnimation(.smooth) {
                        Menu {
                            if viewModel.isLoadingClasses {
                                Button {
                                    // Disabled while loading
                                } label: {
                                    HStack {
                                        ProgressView()
                                            .scaleEffect(0.8)
                                        Text("Loading...")
                                    }
                                }
                                .disabled(true)
                            } else if viewModel.classes.isEmpty {
                                Button {
                                } label: {
                                    Text("No classes available")
                                }
                                .disabled(true)
                            } else {
                                ForEach(viewModel.classes) { classItem in
                                    Button(classItem.name) {
                                        viewModel.selectedClass = classItem.name
                                        viewModel.selectedClassId = classItem.id
                                        viewModel.selectMenu = classItem.name
                                    }
                                }
                            }
                        } label: {
                            HStack {
                                Text(viewModel.selectMenu.isEmpty ?
                                     languageManager.localizedString(forKey: "select_class") :
                                        viewModel.selectMenu)
                                .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.042))
                                .fontWeight(.medium)
                                .foregroundColor(colorScheme == .light ? Color.black.opacity(0.56) : Color.white.opacity(0.56))
                                Spacer()
                                
                                Rectangle()
                                    .fill(Color.gray.opacity(0.1))
                                    .frame(width: geometry.size.width * 0.1, height: geometry.size.height * 0.05)
                                    .cornerRadius(8, corners: .allCorners)
                                    .overlay(
                                        Image(systemName: "chevron.down")
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: geometry.size.width * 0.04)
                                            .foregroundColor(colorScheme == .light ? Color.black.opacity(0.56) : Color.white.opacity(0.56))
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
                    }
                } else if viewModel.selectedRole == .staff {
                    withAnimation(.smooth) {
                        Menu {
                            ForEach(viewModel.departments) { department in
                                Button(department.name) {
                                    viewModel.selectedInstructor = department.name
                                    viewModel.selectMenu = department.name
                                }
                            }
                        } label: {
                            HStack {
                                Text(viewModel.selectMenu.isEmpty ?
                                     languageManager.localizedString(forKey: "select_department") :
                                        viewModel.selectMenu)
                                .foregroundColor(colorScheme == .light ? Color.black.opacity(0.56) : Color.white.opacity(0.56))
                                .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.042))
                                .fontWeight(.medium)
                                Spacer()
                                
                                Rectangle()
                                    .fill(Color.gray.opacity(0.1))
                                    .frame(width: geometry.size.width * 0.1, height: geometry.size.height * 0.05)
                                    .cornerRadius(8, corners: .allCorners)
                                    .overlay(
                                        Image(systemName: "chevron.down")
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: geometry.size.width * 0.04)
                                            .foregroundColor(colorScheme == .light ? Color.black.opacity(0.56) : Color.white.opacity(0.56))
                                    )
                            }
                        }
                        .padding(10)
                        .frame(maxWidth: .infinity)
                        .background(Color.gray.opacity(0.05))
                        .cornerRadius(10)
                        .overlay(
                            RoundedRectangle(cornerRadius: geometry.size.width * 0.03)
                                .stroke(colorScheme == .light ? Color.gray.opacity(0.4) : Color.white.opacity(0.4), lineWidth: 0.5)
                        )
                    }
                }
            }
            
            // Status Filter
            HStack {
                Text(languageManager.localizedString(forKey: "status"))
                    .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.04))
                    .fontWeight(.medium)
                    .padding(.bottom, 4)
                    .padding(.top, 10)
                Spacer()
                ResetButtonView(geometry: geometry, resetType: .status, onReset: resetStatus)
            }
            
            Menu {
                Button("On Time") {
                    viewModel.selectedStatus = "On Time"
                }
                Button("Late") {
                    viewModel.selectedStatus = "Late"
                }
                Button("Permission") {
                    viewModel.selectedStatus = "Permission"
                }
                Button("Miss Check") {
                    viewModel.selectedStatus = "Miss Check"
                }
            } label: {
                HStack {
                    Text(viewModel.selectedStatus.isEmpty ?
                         languageManager.localizedString(forKey: "select_status") :
                         viewModel.selectedStatus)
                        .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.042))
                        .fontWeight(.medium)
                        .foregroundColor(colorScheme == .light ? Color.black.opacity(0.56) : Color.white.opacity(0.56))
                    Spacer()

                    Rectangle()
                        .fill(colorScheme == .light ? Color.white.opacity(0.1) : Color.gray.opacity(0.1))
                        .frame(width: geometry.size.width * 0.1, height: geometry.size.height * 0.05)
                        .cornerRadius(8, corners: .allCorners)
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
                
                Spacer()
                
                Button(action: {
                    let role = viewModel.selectedRole == .student ? "STUDENT" :
                               viewModel.selectedRole == .staff ? "STAFF" : nil
                    let classId = viewModel.selectedRole == .student ?
                                  viewModel.selectedClassId : nil
                    let attendanceStatus = convertStatusToBackend(viewModel.selectedStatus)
                    let fromDate = viewModel.selectFilterDateLeft?.toDateString()
                    let toDate = viewModel.selectFilterDateRight?.toDateString()
                    
                    onApplyFilters(role, classId, attendanceStatus, fromDate, toDate)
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
    
    private func convertStatusToBackend(_ status: String) -> String? {
        switch status {
        case "On Time": return "ON_TIME"
        case "Late": return "LATE"
        case "Permission": return "PERMISSION"
        case "Miss Check": return "MISS_SCAN"
        default: return nil
        }
    }
}

#Preview {
    GeometryReader { geometry in
        AdminSheetView(
            viewModel: AdminSheetViewModel(),
            geometry: geometry
        ) { _, _, _, _, _ in }
    }
    .environmentObject(LanguageManager.shared)
}
