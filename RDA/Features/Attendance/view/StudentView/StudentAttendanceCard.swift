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
    let date: Date
    let checkInTime: String
    let checkInStatus: String
    let checkOutTime: String
    let checkOutStatus: String
    let color: Color
    
    @EnvironmentObject var languageManager : LanguageManager

    var body: some View {
        GeometryReader { geometry in
            HStack(spacing: 0) {
                Rectangle()
                    .fill(color)
                    .frame(width: 10)
                    .cornerRadius(3, corners: [.topLeft, .bottomLeft])

                VStack(alignment: .leading, spacing: 12) {
                    Text(date.shortFormattedDate())
                        .font(.custom(languageManager.getFont(), size: geometry.size.width*0.045))
                        .fontWeight(.semibold)
                        .foregroundColor(.black)
                        .padding(.top, 8)

                    HStack(spacing: 12) {
                        // Check in
                        HStack {
                            ZStack {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.blue.opacity(0.1))
                                    .frame(width: geometry.size.width * 0.1, height: geometry.size.width * 0.1)
                                Image("Check-In")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: geometry.size.width * 0.06, height: geometry.size.width * 0.06)
                            }
                            VStack(alignment: .leading, spacing: 3) {
                                Text(checkInTime)
                                    .font(.custom(languageManager.getFont(), size: geometry.size.width*0.038))
                                    .foregroundColor(.black)
                                Text(checkInStatus)
                                    .font(.custom(languageManager.getFont(),size :geometry.size.width*0.038))
                                    .fontWeight(.semibold)
                                    .foregroundColor(statusColor(for: checkInStatus))
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        // Check Out
                        HStack {
                            ZStack {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.blue.opacity(0.1))
                                    .frame(width: geometry.size.width * 0.1, height: geometry.size.width * 0.1)
                                Image("Check-out")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: geometry.size.width * 0.06, height: geometry.size.width * 0.06)
                            }
                            VStack(alignment: .leading, spacing: 3) {
                                Text(checkOutTime)
                                    .font(.custom(languageManager.getFont(), size: geometry.size.width*0.038))
                                    .foregroundColor(.black)
                                Text(checkOutStatus)
                                    .font(.custom(languageManager.getFont(),size :geometry.size.width*0.038))
                                    .fontWeight(.semibold)
                                    .foregroundColor(statusColor(for: checkOutStatus))
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.bottom, 10)
                }
                .padding(.horizontal)
                .background(Color.white)
            }
            .background(Color.white)
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
        }
        .frame(height: 120)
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
}

#Preview {
    VStack(spacing: 12) {
        StudentAttendanceCard(
            date: Date(),
            checkInTime: "07:20 AM",
            checkInStatus: "Check-In",
            checkOutTime: "05:10 PM",
            checkOutStatus: "Check-Out",
            color: .prime
        )
        StudentAttendanceCard(
            date: Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date(),
            checkInTime: "07:20 AM",
            checkInStatus: "Check-In",
            checkOutTime: "04:30 PM",
            checkOutStatus: "Early Check-Out",
            color: .warning
        )

        StudentAttendanceCard(
            date: Calendar.current.date(byAdding: .day, value: -2, to: Date()) ?? Date(),
            checkInTime: "08:20 AM",
            checkInStatus: "Late Check-In",
            checkOutTime: "05:10 PM",
            checkOutStatus: "Check-Out",
            color: .orange
        )

        StudentAttendanceCard(
            date: Calendar.current.date(byAdding: .day, value: -3, to: Date()) ?? Date(),
            checkInTime: "00:00 AM",
            checkInStatus: "Miss Check-In",
            checkOutTime: "00:00 PM",
            checkOutStatus: "Miss Check-Out",
            color: .red
        )
    }
    .environmentObject(LanguageManager.shared)
}
