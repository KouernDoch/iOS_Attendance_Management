import SwiftUI

struct StaffAttendenceView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @StateObject private var staffViewModel = StaffAttendaceViewModel()
    @State private var userRoles: UserRoles = .staff
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    
    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                VStack {
                    HeaderComponentView(userRoles: $userRoles, geometry: geometry)
                    
                    VStack(alignment: .leading, spacing: 15) {
                        ScrollView {
                            VStack {
                                DateSelect { selectedMonth in
                                    staffViewModel.filterByMonth(selectedMonth)
                                }
                            }
                            
                            HStack {
                                Text(languageManager.localizedString(forKey: "list_attendance"))
                                    .font(.custom(languageManager.getFont(),
                                                  size: geometry.size.width * 0.047))
                                Spacer()
                                
                                Menu {
                                    ForEach(staffViewModel.filterOptions, id: \.self) { status in
                                        Button {
                                            staffViewModel.toggleFilter(status)
                                        } label: {
                                            HStack {
                                                Text(languageManager.localizedString(forKey: status.localizedKey))
                                                Spacer()
                                                Image(systemName: staffViewModel.isFilterSelected(status) ? "checkmark.square.fill" : "square")
                                                    .foregroundColor(staffViewModel.isFilterSelected(status) ? .blue : .gray)
                                            }
                                        }
                                    }
                                } label: {
                                    ZStack {
                                        Image(colorScheme == .dark ? "WhiteFilter" : "Filter")
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: geometry.size.width * 0.05)
                                    }
                                }
                            }
                            .padding(.horizontal)
                            
                            if staffViewModel.isLoading {
                                ForEach(0..<5, id: \.self) { _ in
                                    StudentAttendanceCardSkreleton()
                                }
                            } else {
                                LazyVStack(spacing: 12) {
                                    if !staffViewModel.filteredAttendanceData.isEmpty {
                                        ForEach(staffViewModel.filteredAttendanceData, id: \.attendanceID) { item in
                                            let info = staffViewModel.cardInfo(for: item)
                                            
                                            StudentAttendanceCard(
                                                date: staffViewModel.formatDate(item.createAt ?? "-- -- --"),
                                                checkInTime: item.checkIn ?? "00:00",
                                                checkInStatus: info.checkInText,
                                                checkOutTime: item.checkOut ?? "00:00",
                                                checkOutStatus: info.checkOutText,
                                                color: info.color,
                                                checkInStatusColor: info.checkInColor,
                                                checkOutStatusColor: info.checkOutColor
                                            )
                                        }
                                    } else {
                                        EmptyCard()
                                            .frame(height: geometry.size.height)
                                            .listRowSeparator(.hidden)
                                    }
                                }
                                .padding(.horizontal)
                                .padding(.bottom, 14)
                            }
                        }
                        .frame(maxHeight: geometry.size.height)
                        .scrollIndicators(.hidden)
                        .refreshable {
                            await staffViewModel.ownStaffAttendance()
                        }
                    }
                }
            }
        }
        .task {
            await staffViewModel.ownStaffAttendance()
        }
    }
}

#Preview {
    StaffAttendenceView()
        .environmentObject(LanguageManager.shared)
}
