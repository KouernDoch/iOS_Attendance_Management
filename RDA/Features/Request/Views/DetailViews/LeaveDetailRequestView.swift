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
    var reasonType: String = "Brief Reason"

    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 20) {
                CustomToolBarProfile(userRoles: .constant(.student), geometry: geometry)
                Divider()
                VStack(alignment:.leading, spacing: 20){
                    Text(requestDetailType == "Overtime" ? "Overtime Information" : "Request Information")
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                        .foregroundStyle(.prime)
                    
                    if(requestDetailType != "Overtime"){
                        HStack{
                            DateView(label: "Start Date", selectedDate: "Apr 27, 2026")
                            DateView(label: "End Date", selectedDate: "Apr 27, 2026")
                        }
                    } else{
                        HStack{
                            DateView(label: "Start At", selectedDate: "05:00 AM", iconUrl: "clock.arrow.circlepath")
                            DateView(label: "End At", selectedDate: "05:00 AM", iconUrl: "clock.arrow.circlepath")
                        }
                    }
                    HStack{
                        DurationLabel(duration: "10 days", isViewOnly: true)
                        if(requestDetailType == "permission"){
                            DurationLabel(duration: "Leave Early", isViewOnly: true, labelName: "Request Type", iconUrl: "circle.grid.2x2")
                        }
                        if(requestDetailType == "Overtime"){
                            DurationLabel(duration: "Apr 26, 2026", isViewOnly: true, labelName: "Date", iconUrl: "calendar")
                        }
                    }
                    if(requestDetailType == "Leave"){
                        FieldView(labelName: "Shift", text: "Morning")
                    }
                    if(requestDetailType == "permission"){
                        HStack{
                            DateView(label: "Start Time", selectedDate: "05:00 AM", iconUrl: "clock.arrow.circlepath")
                            DateView(label: "End Time", selectedDate: "05:00 AM", iconUrl: "clock.arrow.circlepath")
                        }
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
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbarBackground(.clear, for: .navigationBar)
            .shadow(radius: 0.5)
            .background(Color.background)
            //.toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "chevron.backward")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(.black)
                            .padding(8)
                            .background(.clear)
                    }
                    .buttonStyle(.plain)
                }
                
                ToolbarItem(placement: .principal) {
                    Text("Leave Detail")
                        .font(.headline)
                        .foregroundStyle(.black)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        // Handle menu or action
                    }) {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 18))
                            .foregroundStyle(.black)
                            .padding(8)
                            .background(.clear)
                            .rotationEffect(Angle.degrees(90))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

#Preview {
    LeaveDetailRequestView()
        .environmentObject(LanguageManager.shared)
}
