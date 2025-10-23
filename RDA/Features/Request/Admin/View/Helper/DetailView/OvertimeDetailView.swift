//
//  OvertimeDetailView.swift
//  RDA
//
//  Created by Eang Kimlong on 10/20/25.
//

import SwiftUI

struct OvertimeDetailView : View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.dismiss) private var dismiss
    
    var requestDetailType = "Overtime Information"
    var reasonType: String = "Brief Reason"
    var role: UserRoles
    var status : Status = .rejected
    var color: Color {
        switch status {
        case .approved:
            return .prime
        case .rejected:
            return .error
        case .pending:
            return .warning
        }
    }
    var body: some View {
        GeometryReader { geometry in
            ZStack{
                Color.background.ignoresSafeArea()
                ScrollView(.vertical, showsIndicators: false){
                    VStack(spacing: 20) {
                        VStack(spacing: 18) {
                            VStack(alignment:.leading, spacing: 20){
                                HStack{
                                    Text(requestDetailType)
                                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                        .foregroundStyle(.prime)
                                    Spacer()
                                    Button(action:{
                                        
                                    }){
                                        Text(languageManager.localizedString(forKey: status.rawValue))
                                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption2).pointSize))
                                            .foregroundStyle(color)
                                            .bold()
                                            .padding(5)
                                            .padding(.horizontal,3)
                                            .overlay{
                                                RoundedRectangle(cornerRadius: 10)
                                                    .fill(color.opacity(0.1))
                                                    .stroke(Color(color), lineWidth: 1)
                                            }
                                    }
                                }
                                Divider()
                                HStack{
                                    DateView(label: "Stand By Instructor", selectedDate: "Kouern Doch", iconUrl: "person")
                                    DateView(label: "Date", selectedDate: "10 Dec, 2025")
                                }
                                HStack{
                                    DateView(label: "Start At", selectedDate: "05:00 AM", iconUrl: "clock.arrow.circlepath")
                                    DateView(label: "End At", selectedDate: "05:00 AM", iconUrl: "clock.arrow.circlepath")
                                }
                                HStack{
                                    DurationLabel(duration: "2 hours", isViewOnly: true)
                                    DurationLabel(duration: "Leave Early", isViewOnly: true, labelName: "Type", iconUrl: "circle.grid.2x2")
                                }
                            }
                            .padding()
                            .padding(.top, 20)
                            .background(.whi)
                            .cornerRadius(15)
                            
                            VStack(alignment:.leading, spacing: 20){
                                HStack{
                                    Text("Member")
                                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                        .foregroundStyle(.prime)
                                    Spacer()
                                    HStack{
                                        Image(systemName: "person.2")
                                            .resizable()
                                            .frame(width: 18, height: 18)
                                        Text(languageManager.localizedString(forKey: "4 Attendaces"))
                                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                                            .bold()
                                    }
                                }
                                Divider()
                                ScrollView(.vertical, showsIndicators: false) {
                                    LazyVGrid(
                                        columns: [GridItem(.flexible())],
                                        spacing: 16
                                    ) {
                                        ForEach(0..<7) { index in
                                            CustomOvertimeRequestCard()
                                        }
                                    }
                                }
                                .frame(width: .infinity, height: 450)
                            }
                            .padding()
                            .padding(.top, 5)
                            .background(.whi)
                            .cornerRadius(15)
                            
                            HStack{
                                CustomRequestManagementButton(iconUrl: "multiply", title: "Reject", color: .error){
                                    
                                }
                                CustomRequestManagementButton(iconUrl: "checkmark", title: "Approve"){
                                    
                                }
                            }
                            Spacer()
                        }
                        .padding()
                    }
                    .navigationBarTitleDisplayMode(.inline)
                    .navigationBarBackButtonHidden(true)
                    .toolbarBackground(.clear, for: .navigationBar)
                    .shadow(radius: 0.2)
                    .background(Color.background)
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
                            Text("Overtime Detail")
                                .font(.headline)
                                .foregroundStyle(.black)
                        }
                        
                        
                    }
                }
            }
        }
    }
}

#Preview {
    NavigationView{
        OvertimeDetailView(role: UserRoles.admin)
            .environmentObject(LanguageManager.shared)
    }
}

