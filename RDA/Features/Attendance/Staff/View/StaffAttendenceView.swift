import SwiftUI

struct StaffAttendenceView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @StateObject private var viewModel = AttendanceViewModel()
    @State private var userRoles: UserRoles = .staff
    @State private var isPresented: Bool = false
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    
    var body: some View {
        NavigationStack{
            GeometryReader { geometry in
                ZStack {
                    VStack(spacing: 15) {
                        HeaderComponentView(userRoles: $userRoles, geometry: geometry)
                        
                            VStack(alignment: .leading, spacing: 15) {
                                ScrollView {
                                    
                                    VStack {
                                        DateSelect { selectedMonth in
                                            print("Filtering by month: \(selectedMonth)")
                                        }
                                    }
                                    
                                    HStack {
                                        Text(languageManager.localizedString(forKey: "list_attendance"))
                                            .font(.custom(languageManager.getFont(),
                                                          size: geometry.size.width * 0.047))
                                        Spacer()
                                        
                                        Menu{
                                            ForEach(viewModel.filterOptions, id: \.self) { status in
                                                Button(action: {
                                                    viewModel.toggleFilter(status)
                                                }, label: {
                                                    HStack {
                                                        Text(languageManager.localizedString(forKey: status.localizedKey))
                                                        Spacer()
                                                        Image(systemName: viewModel.isFilterSelected(status) ? "checkmark.square.fill" : "square")
                                                            .foregroundColor(viewModel.isFilterSelected(status) ? .blue : .gray)
                                                    }
                                                })
                                            }
                                        }
                                        label: {
                                            Image(colorScheme == .dark ? "WhiteFilter" : "Filter")
                                                .resizable()
                                                .scaledToFit()
                                                .frame(width: geometry.size.width * 0.05)
                                        }
                                    }
                                    .padding()

                                    
                                    LazyVStack(spacing: 12) {
                                        ForEach(viewModel.filteredAttendanceData, id: \.id) { attendance in
                                            StudentAttendanceCard(
                                                date: viewModel.formatDate(attendance.date),
                                                checkInTime: viewModel.formatCheckInTime(attendance.checkInTime),
                                                checkInStatus: attendance.checkInStatus.text,
                                                checkOutTime: attendance.checkOutTime != nil && attendance.checkOutTime != "00:00"
                                                ? viewModel.formatCheckOutTime(attendance.checkOutTime!)
                                                : "00:00 PM",
                                                checkOutStatus: attendance.checkOutStatus.text,
                                                color: attendance.checkInStatus.color
                                            )
                                        }
                                    }
                                    .padding(.bottom)
                                    .padding(.horizontal)
                                }
                                .frame(maxHeight: geometry.size.height * 1)
                                .scrollIndicators(.hidden)
                            }
                        }
                    }
                .onChange(of: viewModel.searchText) { oldValue, newValue in
                    viewModel.updateSearchText(newValue)
                }
            }
        }
    }
}

#Preview {
    StaffAttendenceView()
        .environmentObject(LanguageManager.shared)
}
