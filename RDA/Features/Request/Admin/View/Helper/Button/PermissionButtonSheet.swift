//
//  ButtonSheet.swift
//  RDA
//
//  Created by Eang Kimlong on 10/20/25.
//

import SwiftUI

//extension Date {
//    var formattedWithDash: String {
//        let formatter = DateFormatter()
//        formatter.dateFormat = "dd-MM-yyyy"
//        return formatter.string(from: self)
//    }
//}

enum FilterRole : String, CaseIterable {
    case student
    case staff
}
struct PermissionButtonSheet : View {
    
    @Binding var selectFilterDateLeft: Date?
    @State private var showPickerLeft = false
    
    @Binding var selectedStatus : Status
    @Binding var selectFilterRole: FilterRole
    
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) var dismiss
    
    var geometry: GeometryProxy
    @Binding var isApplyFilter: Bool
    private func resetRole() {
        selectFilterRole = .student
    }
        
    private func resetDateRange() {
        selectFilterDateLeft = nil
        showPickerLeft = false
    }
        
    private func resetStatus() {
        //selectedStatus = .pending
    }
        
    private func resetAll() {
        selectFilterRole = .student
        selectFilterDateLeft = nil
        showPickerLeft = false
    }
    
    var body: some View {
        VStack(alignment: .leading){
            Text(languageManager.localizedString(forKey: "Filter by"))
                .foregroundColor(colorScheme == .light ? Color.black.opacity(0.8) : Color.white)
                .font(.custom(languageManager.getFont(), size: geometry.size.width*0.04))
//                .padding(.top,10)
                .padding(.bottom, 10)
            
            HStack{
                Text(languageManager.localizedString(forKey: "role_of_user"))
                    .font(.custom(languageManager.getFont(), size: geometry.size.width*0.04))
                    .fontWeight(.medium)
                    .padding(.bottom,4)
                Spacer()
                ResetButtonView(geometry: geometry, resetType: .role, onReset: resetRole)
            }
            
            HStack{
                
                Button(action : {
                    selectFilterRole = .student
                    
                }){
                    if selectFilterRole == .student{
                        Image(systemName: "checkmark")
                    }
                    Text(languageManager.localizedString(forKey: "student"))
                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.04))
                        .foregroundColor( selectFilterRole == .student ? Color.prime : Color.black)
                }
                .padding(14)
                .frame(maxWidth: .infinity)
                .background(Color.white)
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: geometry.size.width*0.03)
                        .stroke(selectFilterRole == .student ? Color.blue : Color.gray.opacity(0.4), lineWidth: selectFilterRole == .student ? 1 : 0.5)
                )
                
                Spacer()
                
                Button(action : {
                    selectFilterRole = .staff
                }){
                    if selectFilterRole == .staff {
                        Image(systemName: "checkmark")
                    }
                    Text(languageManager.localizedString(forKey: "staff"))
                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.04))
                        .foregroundColor(selectFilterRole == .staff ? Color.prime : Color.black)
                }
                .padding(14)
                .frame(maxWidth: .infinity)
                .background(Color.white)
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: geometry.size.width*0.03)
                        .stroke(selectFilterRole == .staff ? Color.blue : Color.gray.opacity(0.4), lineWidth: selectFilterRole == .staff ? 1 : 0.5)
                )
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
                    showPickerLeft.toggle()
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
                    .frame(minWidth: 400, minHeight: 400)
                    .presentationCompactAdaptation(.popover)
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
                Button("\(Status.approved.rawValue)") {
                    selectedStatus = .approved
                 }
                 Button("\(Status.rejected.rawValue)") {
                     selectedStatus = .rejected
                 }
                 Button("\(Status.pending.rawValue)") {
                     selectedStatus = .pending
                 }
             } label: {
                 HStack{
                     Text(selectedStatus.rawValue.isEmpty ? languageManager.localizedString(forKey: "select_status") : selectedStatus.rawValue)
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
                
                
                Button(action : {
                    isApplyFilter = true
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


//#Preview {
//    GeometryReader { geometry in
//        PermissionButtonSheet(selectedStatus: .constant(Status.approved),geometry: geometry)
//    }
//    .environmentObject(LanguageManager.shared)
//}

