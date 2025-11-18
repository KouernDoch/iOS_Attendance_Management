import SwiftUI

struct StudentAttendenceView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @StateObject private var studentViewModel = StudentAttendanceViewModel()
    @State private var userRoles: UserRoles = .student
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
                                    studentViewModel.filterByMonth(selectedMonth)
                                }
                            }
                            
                            HStack {
                                Text(languageManager.localizedString(forKey: "list_attendance"))
                                    .font(.custom(languageManager.getFont(),
                                                  size: geometry.size.width * 0.047))
                                Spacer()
                                
                                Menu {
                                    ForEach(studentViewModel.filterOptions, id: \.self) { status in
                                        Button {
                                            studentViewModel.toggleFilter(status)
                                        } label: {
                                            HStack {
                                                Text(languageManager.localizedString(forKey: status.localizedKey))
                                                Spacer()
                                                Image(systemName: studentViewModel.isFilterSelected(status) ? "checkmark.square.fill" : "square")
                                                    .foregroundColor(studentViewModel.isFilterSelected(status) ? .blue : .gray)
                                            }
                                        }
                                    }
                                }
                                label: {
                                    ZStack {
                                        Image(colorScheme == .dark ? "WhiteFilter" : "Filter")
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: geometry.size.width * 0.05)
                                        
                                    }
                                }
                            }
                            .padding(.horizontal)
                            
                            if studentViewModel.isLoading {
                                ForEach(0..<5, id: \.self) { _ in
                                    StudentAttendanceCardSkreleton(geometry: geometry)
                                }
                            } else {
                                LazyVStack(spacing: 12) {
                                    if !studentViewModel.filteredAttendanceData.isEmpty {
                                        ForEach(studentViewModel.filteredAttendanceData, id: \.attendanceID) { item in
                                            let info = studentViewModel.cardInfo(for: item)
                                            
                                            StudentAttendanceCard(
                                                date: studentViewModel.formatDate(item.createAt ?? "-- -- --"),
                                                checkInTime: studentViewModel.formatCheckInTime(item.checkIn ?? "00:00"),
                                                checkInStatus: info.checkInText,
                                                checkOutTime: studentViewModel.formatCheckOutTime(item.checkOut ?? "00:00"),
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
                            }
                            ForEach(studentViewModel.filterOptions, id: \.self) { status in
                                Button {
                                    studentViewModel.toggleFilter(status)
                                } label: {
                                    HStack {
                                        Text(languageManager.localizedString(forKey: status.localizedKey))
                                        Spacer()
                                        Image(systemName: studentViewModel.isFilterSelected(status) ? "checkmark.square.fill" : "square")
                                            .foregroundColor(studentViewModel.isFilterSelected(status) ? .blue : .gray)
                                    }
                                }
                            }
                        }
                        .frame(maxHeight: geometry.size.height)
                        .scrollIndicators(.hidden)
                        .refreshable {
                            await studentViewModel.fetchAttendance()
                        }
                    }
                }
            }
        }
        .task {
            await studentViewModel.fetchAttendance()
        }
    }
}

#Preview {
    StudentAttendenceView()
        .environmentObject(LanguageManager.shared)
}
