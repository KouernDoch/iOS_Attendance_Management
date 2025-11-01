//
//  PopupButton.swift
//  RDA
//
//  Created by Eang Kimlong on 10/15/25.
//

import SwiftUI
import Foundation

struct PopupButton: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    
    @Binding var isPopup: Bool
    @Binding var showOvertimeRequest: Bool
    @Binding var showLeaveRequest: Bool
    @Binding var showPermissionRequest: Bool
    let role : String
//    var requestTypes: [(String, String, String)] {
//        if role.lowercased() == "student" {
//            return [
//                ("OvertimeRequest", "gauge.with.needle", "Overtime Request"),
//                ("LeaveRequest", "ipad.and.arrow.forward", "Leave Request"),
//                ("PermissionRequest", "text.document", "Permission Request")
//            ]
//        } else if role.lowercased() == "staff" {
//            return [
//                ("LeaveRequest", "ipad.and.arrow.forward", "Leave Request"),
//                ("PermissionRequest", "text.document", "Permission Request")
//            ]
//        } else {
//            return []
//        }
//    }
    var requestTypes: [(String, String, String)] =
       [
                ("OvertimeRequest", "gauge.with.needle", "Overtime Request"),
                ("LeaveRequest", "ipad.and.arrow.forward", "Leave Request"),
                ("PermissionRequest", "text.document", "Permission Request")
        ]

    
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            
            Button(action: {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.7, blendDuration: 0.1)) {
                    isPopup.toggle()
                }
            }){
                Capsule()
                    .fill(.secon)
                    .frame(width: 50, height: 50)
                    .overlay{
                        Image(systemName: isPopup ? "multiply" :"plus")
                            .frame(width: 15, height: 15, alignment: .center)
                            .foregroundColor(.white)
                            .rotationEffect(.degrees(isPopup ? 45 : 0))
                    }
                    .scaleEffect(isPopup ? 1.1 : 1.0)
                    .shadow(radius: isPopup ? 8 : 4, x: 0, y: isPopup ? 4 : 2)
            }
            .padding(.trailing, 16)
            .padding(.bottom, 55)
            .animation(.spring(response: 0.4, dampingFraction: 0.7), value: isPopup)
            
            if isPopup {
                VStack(spacing: 10) {
                    ForEach(Array(requestTypes.enumerated()), id: \.element.0) { index, requestType in
                        Button(action: {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                isPopup = false
                            }
                            
                            // Small delay before showing sheet for smooth transition
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                switch requestType.0 {
                                case "OvertimeRequest":
                                    showOvertimeRequest = true
                                case "LeaveRequest":
                                    showLeaveRequest = true
                                case "PermissionRequest":
                                    showPermissionRequest = true
                                default:
                                    break
                                }
                            }
                        }) {
                            HStack(spacing: 12) {
                                Image(systemName: requestType.1)
                                    .foregroundColor(.white)
                                    .frame(width: 20, height: 20)
                                    .padding()
                                    .background(.prime)
                                    .clipShape(.capsule)
                                    .scaleEffect(isPopup ? 1.0 : 0.8)
                                
                                Text(languageManager.localizedString(forKey: requestType.2))
                                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                                    .bold()
                                    .foregroundColor(.prime)
                                Spacer()
                            }
                            .frame(width: 240)
                            .padding(6)
                            .background(.white)
                            .clipShape(.capsule)
                            .shadow(radius: 4, x: 0, y: 2)
                        }
                        .transition(.asymmetric(
                            insertion: .scale(scale: 0.8)
                                .combined(with: .opacity)
                                .combined(with: .offset(y: 20))
                                .animation(.spring(response: 0.5, dampingFraction: 0.8)
                                    .delay(Double(index) * 0.1)),
                            removal: .scale(scale: 0.8)
                                .combined(with: .opacity)
                                .combined(with: .offset(y: 20))
                                .animation(.spring(response: 0.3, dampingFraction: 0.8))
                        ))
                    }
                }
                .padding(.trailing, 16)
                .offset(y: -120)
                .transition(.asymmetric(
                    insertion: .scale(scale: 0.9)
                        .combined(with: .opacity)
                        .combined(with: .offset(y: 20)),
                    removal: .scale(scale: 0.9)
                        .combined(with: .opacity)
                        .combined(with: .offset(y: 20))
                ))
            }
            
        }
        .fullScreenCover(isPresented: $showOvertimeRequest) {
            NavigationStack{
                OvertimeRequestView()
            }
        }
        .fullScreenCover(isPresented: $showLeaveRequest) {
            NavigationStack{
                LeaveRequestView()
            }
        }
        .fullScreenCover(isPresented: $showPermissionRequest) {
            NavigationStack{
                PermissionRequestView()
            }
        }
    }
    
}

//#Preview {
//    PopupButton(
//        isPopup: .constant(false),
//        showOvertimeRequest: .constant(false),
//        showLeaveRequest: .constant(false),
//        showPermissionRequest: .constant(false)
//    )
//    .environmentObject(LanguageManager.shared)
//}
