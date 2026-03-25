
//
//  AttendanceCard.swift
//  RDA
//
//  Created by sovanara  on 13/10/25.
//

import SwiftUI

struct AdminAttendanceCard: View {
    let fullName: String
    let image : String
    let info : String
    let date: String
    let checkInTime: String
    let checkInStatus: String
    let checkOutTime: String
    let checkOutStatus: String
    let color: Color
    @StateObject var adminAttendanceViewModel = AdminAttendanceViewModel()
    
    var checkRoles: SelectFilterRole = .student
    
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var languageManager: LanguageManager
    
    var body: some View {
        GeometryReader { geometry in
            let cardRadius: CGFloat = 16
            let surfaceColor: Color = (colorScheme == .dark)
                ? Color(uiColor: .secondarySystemGroupedBackground)
                : Color.white
            let inTint = statusColor(for: checkInStatus)
            let outTint = statusColor(for: checkOutStatus)
            
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: cardRadius, style: .continuous)
                    .fill(surfaceColor)
                    .overlay(
                        RoundedRectangle(cornerRadius: cardRadius, style: .continuous)
                            .stroke(
                                colorScheme == .dark ? Color.gray.opacity(0.20) : Color.gray.opacity(0.08),
                                lineWidth: 1
                            )
                    )
                    // Neutral lift
                    .shadow(
                        color: .black.opacity(colorScheme == .dark ? 0.35 : 0.07),
                        radius: 14,
                        x: 0,
                        y: 8
                    )
                    // Subtle status-tint glow
                    .shadow(
                        color: color.opacity(colorScheme == .dark ? 0.16 : 0.10),
                        radius: 10,
                        x: 0,
                        y: 0
                    )
                
                HStack(spacing: 0) {
                    Rectangle()
                        .fill(color)
                        .frame(width:10)
                        .cornerRadius(25, corners: [.topLeft, .bottomLeft])
                    
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 10) {
                            HStack(spacing: 12) {
                                KFImageView(
                                    imageUrl: image,
                                    size: geometry.size.width * 0.13,
                                    cornerRadius: 25
                                )
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(fullName)
                                        .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.04))
                                        .fontWeight(.semibold)
                                        .foregroundColor(colorScheme == .dark ? .white : .black)
                                        .lineLimit(1)
                                    
                                    Text(info)
                                        .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.035))
                                        .foregroundColor(colorScheme == .dark ? .white : .black)
                                        .lineLimit(1)
                                }
                            }
                            
                            Spacer()
                            
                            Text(adminAttendanceViewModel.formatDateSlash(date))
                                .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.04))
                                .fontWeight(.medium)
                                .foregroundColor(colorScheme == .dark ? .white : .black)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(
                                    Capsule(style: .continuous)
                                        .fill(color.opacity(colorScheme == .dark ? 0.18 : 0.10))
                                )
                        }
                        .padding(.bottom, 10)
                        
                        HStack(spacing: 12) {
                            // Check in
                            HStack(spacing: 10) {
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(inTint.opacity(colorScheme == .dark ? 0.22 : 0.12))
                                    .frame(width: geometry.size.width * 0.1, height: geometry.size.width * 0.1)
                                    .overlay(
                                        Image("Check-In")
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: geometry.size.width * 0.06, height: geometry.size.width * 0.06)
                                            .opacity(0.98)
                                    )
                                
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(checkInTime)
                                        .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.038))
                                        .foregroundColor(colorScheme == .dark ? .white : .black)
                                    
                                    Text(checkInStatus)
                                        .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.038))
                                        .fontWeight(.semibold)
                                        .foregroundColor(inTint)
                                        .lineLimit(1)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            
                            // Check Out
                            HStack(spacing: 10) {
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(outTint.opacity(colorScheme == .dark ? 0.22 : 0.12))
                                    .frame(width: geometry.size.width * 0.1, height: geometry.size.width * 0.1)
                                    .overlay(
                                        Image("Check-out")
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: geometry.size.width * 0.06, height: geometry.size.width * 0.06)
                                            .opacity(0.98)
                                    )
                                
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(checkOutTime)
                                        .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.038))
                                        .foregroundColor(colorScheme == .dark ? .white : .black)
                                    
                                    Text(checkOutStatus)
                                        .font(.custom(languageManager.getFont(), size: geometry.size.width * 0.038))
                                        .fontWeight(.semibold)
                                        .foregroundColor(outTint)
                                        .lineLimit(1)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(.bottom, 5)
                    }
                    .padding(.horizontal, 14)
                }
                .padding(.vertical, 3)
            }
        }
        .frame(height: 155)
    }
    
    private func statusColor(for status: String) -> Color {
        switch status.lowercased() {
        case "check-in", "check-out":
            return .prime
        case "late check-in", "early check-out":
            return .warning
        case "miss check-in", "miss check-out":
            return .error
        case "permission":
            return .gray
        default:
            return .gray
        }
    }
    
    private func formatDateString(_ input: String) -> String {
        let isoFormatter = DateFormatter()
        if let date = isoFormatter.date(from: input) {
            let output = DateFormatter()
            output.dateFormat = "dd/MM/yyyy"
            return output.string(from: date)
        }
        return input
    }
}

#Preview {
    VStack(spacing: 12) {
        AdminAttendanceCard(
            fullName: "Moeurn Sovanara",
            image: "pic",
            info: "Class PVH",
            date: "2025-10-13T00:00:00Z",
            checkInTime: "07:20 AM",
            checkInStatus: "Check-In",
            checkOutTime: "05:10 PM",
            checkOutStatus: "Check-Out",
            color: .prime
        )
        AdminAttendanceCard(
            fullName: "Sou Phallin",
            image: "pic",
            info: "Class SR",
            date: "2025-10-12T00:00:00Z",
            checkInTime: "07:20 AM",
            checkInStatus: "Check-In",
            checkOutTime: "04:30 PM",
            checkOutStatus: "Early Check-Out",
            color: .warning
        )
    }
    .environmentObject(LanguageManager.shared)
}

