
//
//  AttendanceCard.swift
//  RDA
//
//  Created by sovanara  on 13/10/25.
//

import SwiftUI


struct AdminAttendanceCard : View {
    let fullName: String
    let date: Date
    let checkInTime: String
    let checkInStatus: String
    let checkOutTime: String
    let checkOutStatus: String
    let color: Color
    
    var checkRoles : SelectFilterRole = .student
 
    @State var instructorName = "Koeurn Doch"

    @State var studentPosition = "class_pvh"
    @State var staffPosition = "it_instructor"
    
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    
    @EnvironmentObject var languageManager : LanguageManager

    var body: some View {
        GeometryReader { geometry in
            HStack(spacing: 0) {
                Rectangle()
                    .fill(color)
                    .frame(width: 10)
                    .cornerRadius(3, corners: [.topLeft, .bottomLeft])

                VStack(alignment: .leading, spacing: 12) {
                    HStack{
                        HStack {
                            Image(checkRoles == .student ? "StudentProfile":"StaffProfile")
                                .resizable()
                                .scaledToFit()
                                .frame(width: geometry.size.width * 0.13,
                                       height: geometry.size.width * 0.13)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            
                            VStack(alignment: .leading, spacing: 5) {
                                // Name
                                Text(checkRoles == .student ? fullName : instructorName)
                                    .font(.custom(languageManager.getFont(),
                                                  size: geometry.size.width * 0.04))
                                    .fontWeight(.semibold)
                                    .foregroundColor(colorScheme == .dark ? Color.white : Color.black)
                                
                                // Position
                                Text(checkRoles == .student ? languageManager.localizedString(forKey: studentPosition) :languageManager.localizedString(forKey: staffPosition))
                                    .font(.custom(languageManager.getFont(),
                                                  size: geometry.size.width * 0.035))
                                    .foregroundColor(colorScheme == .dark ? Color.white : Color.black)
                            }
                        }
                        
                        Spacer()
                        
                        Text(date.shortFormattedDate())
                            .font(.custom(languageManager.getFont(),
                                          size: geometry.size.width * 0.04))
                            .fontWeight(.medium)
                            .foregroundColor(colorScheme == .dark ? Color.white : Color.black)
                    }
                    .padding(.bottom, 10)
                    
                    HStack(spacing: 12) {
                        // Check in
                        HStack {
                            ZStack {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(colorScheme == .dark ? Color.blue.opacity(0.2) : Color.blue.opacity(0.1))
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
                                    .foregroundColor(statusColor(for: checkInStatus))
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        // Check Out
                        HStack {
                            ZStack {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(colorScheme == .dark ? Color.blue.opacity(0.2) : Color.blue.opacity(0.1))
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
                                    .foregroundColor(statusColor(for: checkOutStatus))
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.bottom, 5)
                }
                .padding(.horizontal)
            }
            .background(colorScheme == .dark ? Color.clear : Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(colorScheme == .dark ? Color.white.opacity(0.6) : Color.clear, lineWidth: 1)
            )
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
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
}

extension Date {
    func shortFormattedDate() -> String {
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "dd/MM/yyyy"
            return dateFormatter.string(from: self)
        }

}

#Preview {
    VStack(spacing: 12) {
        AdminAttendanceCard(
            fullName: "Moeurn Sovanara",
            date: Date(),
            checkInTime: "07:20 AM",
            checkInStatus: "Check-In",
            checkOutTime: "05:10 PM",
            checkOutStatus: "Check-Out",
            color: .prime
        )
        AdminAttendanceCard(
            fullName: "Sou Phallin",
            date: Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date(),
            checkInTime: "07:20 AM",
            checkInStatus: "Check-In",
            checkOutTime: "04:30 PM",
            checkOutStatus: "Early Check-Out",
            color: .warning
        )

        AdminAttendanceCard(
            fullName: "Nhanh Kimson",
            date: Calendar.current.date(byAdding: .day, value: -2, to: Date()) ?? Date(),
            checkInTime: "08:20 AM",
            checkInStatus: "Late Check-In",
            checkOutTime: "05:10 PM",
            checkOutStatus: "Check-Out",
            color: .orange
        )

        AdminAttendanceCard(
            fullName: "Y MengSea",
            date: Calendar.current.date(byAdding: .day, value: -3, to: Date()) ?? Date(),
            checkInTime: "00:00 AM",
            checkInStatus: "Miss Check-In",
            checkOutTime: "00:00 PM",
            checkOutStatus: "Miss Check-Out",
            color: .red
        )
        
        AdminAttendanceCard(
            fullName: "Tun Seng Ngoun",
            date: Date(),
            checkInTime: "00:00 AM",
            checkInStatus: "Miss Check-In",
            checkOutTime: "00:00 PM",
            checkOutStatus: "Miss Check-Out",
            color: .prime
        )
        
    }
    .environmentObject(LanguageManager.shared)
}
