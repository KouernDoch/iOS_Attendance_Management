//
//  AttendanceCard.swift
//  RDA
//
//  Created by sovanara  on 13/10/25.
//

import SwiftUI

extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

struct StudentAttendanceCard: View {
    let date: String
    let checkInTime: String
    let checkInStatus: String
    let checkOutTime: String
    let checkOutStatus: String
    let color: Color
    let checkInStatusColor: Color?
    let checkOutStatusColor: Color?
    
    @EnvironmentObject var languageManager : LanguageManager
    @Environment(\.colorScheme) var colorScheme : ColorScheme
    
    init(
        date: String,
        checkInTime: String,
        checkInStatus: String,
        checkOutTime: String,
        checkOutStatus: String,
        color: Color,
        checkInStatusColor: Color? = nil,
        checkOutStatusColor: Color? = nil
    ) {
        self.date = date
        self.checkInTime = checkInTime
        self.checkInStatus = checkInStatus
        self.checkOutTime = checkOutTime
        self.checkOutStatus = checkOutStatus
        self.color = color
        self.checkInStatusColor = checkInStatusColor
        self.checkOutStatusColor = checkOutStatusColor
    }

    var body: some View {
        GeometryReader { geometry in
            HStack(spacing: 0) {
                Rectangle()
                    .fill(color)
                    .frame(width: 10)
                    .cornerRadius(3, corners: [.topLeft, .bottomLeft])

                VStack(alignment: .leading, spacing: 12) {
                    Text(date)
                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.045))
                        .fontWeight(.semibold)
                        .foregroundColor(colorScheme == .dark ? Color.white : Color.black)
                        .padding(.top, 8)

                    HStack(spacing: 12) {
                        HStack {
                            ZStack {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(colorScheme == .dark ? Color.prime.opacity(0.3) : Color.blue.opacity(0.1))
                                    .frame(width: geometry.size.width * 0.1, height: geometry.size.width * 0.1)
                                Image("Check-In")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: geometry.size.width * 0.06, height: geometry.size.width * 0.06)
                            }
                            VStack(alignment: .leading, spacing: 3) {
                                Text(checkInTime)
                                    .font(.custom(languageManager.getFont(), size: geometry.size.width*0.038))
                                    .foregroundColor(colorScheme == .dark ? Color.white : Color.black)
                                Text(checkInStatus)
                                    .font(.custom(languageManager.getFont(),size :geometry.size.width*0.038))
                                    .fontWeight(.semibold)
                                    .foregroundColor(checkInStatusColor ?? statusColor(for: checkInStatus))
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        HStack {
                            ZStack {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(colorScheme == .dark ? Color.prime.opacity(0.3) : Color.prime.opacity(0.1))
                                    .frame(width: geometry.size.width * 0.1, height: geometry.size.width * 0.1)
                                Image("Check-out")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: geometry.size.width * 0.06, height: geometry.size.width * 0.06)
                            }
                            VStack(alignment: .leading, spacing: 3) {
                                Text(checkOutTime)
                                    .font(.custom(languageManager.getFont(), size: geometry.size.width*0.038))
                                    .foregroundColor(colorScheme == .dark ? Color.white : Color.black)
                                Text(checkOutStatus)
                                    .font(.custom(languageManager.getFont(),size :geometry.size.width*0.038))
                                    .fontWeight(.semibold)
                                    .foregroundColor(checkOutStatusColor ?? statusColor(for: checkOutStatus))
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.bottom, 10)
                }
                .padding(.horizontal)
            }
            .background(colorScheme == .dark ? Color.clear : Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(colorScheme == .dark ? Color.gray.opacity(0.3) : Color.clear, lineWidth: 2)
            )
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
        }
        .frame(height: 120)
    }

    private func statusColor(for status: String) -> Color {
        // Handle exact status text strings
        switch status {
        case "Check-In", "Check-Out":
            return .prime
        case "Late Check-In", "Early Check-Out":
            return .warning
        case "Miss Check-In", "Miss Check-Out":
            return .error
        case "Permission":
            return .gray
        case "--":
            return .gray
        default:
            return .gray
        }
    }
}

#Preview {
    VStack(spacing: 12) {
        StudentAttendanceCard(
            date: "18 Oct 2025",
            checkInTime: "07:20 AM",
            checkInStatus: "Check-In",
            checkOutTime: "05:10 PM",
            checkOutStatus: "Check-Out",
            color: .prime
        )
        StudentAttendanceCard(
            date: "19 Oct 2025",
            checkInTime: "07:20 AM",
            checkInStatus: "Check-In",
            checkOutTime: "04:30 PM",
            checkOutStatus: "Early Check-Out",
            color: .warning
        )

        StudentAttendanceCard(
            date: "17 Oct 2025",
            checkInTime: "08:20 AM",
            checkInStatus: "Late Check-In",
            checkOutTime: "05:10 PM",
            checkOutStatus: "Check-Out",
            color: .orange
        )

        StudentAttendanceCard(
            date: "20 Oct 2025" ,
            checkInTime: "00:00 AM",
            checkInStatus: "Miss Check-In",
            checkOutTime: "00:00 PM",
            checkOutStatus: "Miss Check-Out",
            color: .red
        )
    }
    .environmentObject(LanguageManager.shared)
}
