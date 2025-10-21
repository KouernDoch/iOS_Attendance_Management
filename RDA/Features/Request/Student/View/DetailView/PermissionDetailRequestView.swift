//
//  PermissionDetailRequestView.swift
//  RDA
//
//  Created by Eang Kimlong on 10/21/25.
//

import SwiftUI

struct PermissionDetailRequestView : View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) private var dismiss
    
    var requestDetailType = "Overtime"
    var reasonType: String = "Reason"
    var role: UserRoles

    @State private var showPicker = false
    @State private var isEdit = false
    @State private var isDelete = false
    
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
                            .bold()
                        HStack{
                            DateView(label: "Start At", selectedDate: "05:00 AM", iconUrl: "clock.arrow.circlepath")
                            DateView(label: "End At", selectedDate: "05:00 AM", iconUrl: "clock.arrow.circlepath")
                        }
                        HStack{
                            DurationLabel(duration: "10 days", isViewOnly: true)
                            DurationLabel(duration: "Leave Early", isViewOnly: true, labelName: "Request Type", iconUrl: "circle.grid.2x2")
                        }
                        HStack{
                            DateView(label: "Start Time", selectedDate: "05:00 AM", iconUrl: "clock.arrow.circlepath")
                            DateView(label: "End Time", selectedDate: "05:00 AM", iconUrl: "clock.arrow.circlepath")
                        }
                        TextEditField(label: reasonType, briefReasonPlaceholder: "I am sick", briefReason: .constant(""), isViewOnly: true, height: 90)
                    }
                    .padding()
                    .padding(.top, 25)
                    .background(.whi)
                    .cornerRadius(15)
                    
                    Spacer()
                }
                .padding()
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
                    Text("Permission Detail")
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
        PermissionDetailRequestView(role: UserRoles.admin)
            .environmentObject(LanguageManager.shared)
    }
}
