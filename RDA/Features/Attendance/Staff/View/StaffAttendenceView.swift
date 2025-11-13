import SwiftUI

struct StaffAttendenceView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @StateObject private var staffViewModel = StaffAttendaceViewModel()
    @State private var userRoles: UserRoles = .staff
    @State private var isPresented: Bool = false
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    
    var body: some View {
        NavigationStack{
            GeometryReader { geometry in
                ZStack {
                    VStack(spacing: 15) {
                        HeaderComponentView(userRoles: $userRoles, geometry: geometry)
                        
                        VStack {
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
                                        ForEach(staffViewModel.filterOptions, id: \.self) { status in
                                            Button(action: {
                                                staffViewModel.toggleFilter(status)
                                            }, label: {
                                                HStack {
                                                    Text(languageManager.localizedString(forKey: status.localizedKey))
                                                    Spacer()
                                                    Image(systemName: staffViewModel.isFilterSelected(status) ? "checkmark.square.fill" : "square")
                                                        .foregroundColor(staffViewModel.isFilterSelected(status) ? .blue : .gray)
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
                                .padding(.horizontal)
                                
                                
                                
                                LazyVStack(spacing: 12) {
                                    if let data = staffViewModel.staffPayload?.items {
                                        ForEach(data, id: \.attendanceID) { da in

                                            
                                            let checkInStatusEnum = AttendanceStatus(fromBackend: da.checkInStatus ?? "")
                                            let checkOutStatusEnum = AttendanceStatus(fromBackend: da.checkOutStatus ?? "")
                                            
                                            let color = (da.checkOutStatus?.isEmpty == false)
                                                ? checkOutStatusEnum.color
                                                : checkInStatusEnum.color
                                            
                                            let checkInStatusText = checkInStatusEnum.text
                                            let checkOutStatusText = (da.checkOutStatus?.isEmpty == false)
                                                ? checkOutStatusEnum.text
                                                : "--"
                                            
                                            let checkOutStatusColorValue = (da.checkOutStatus?.isEmpty == false)
                                                ? checkOutStatusEnum.color
                                                : nil
                                            
                                                                                    
                                            StudentAttendanceCard(
                                                date: da.createAt ?? "-- -- --",
                                                checkInTime: staffViewModel.formatCheckInTime(da.checkIn ?? "00:00"),
                                                checkInStatus: checkInStatusText,
                                                checkOutTime: staffViewModel.formatCheckOutTime(da.checkOut ?? "00:00"),
                                                checkOutStatus: checkOutStatusText,
                                                color: color,
                                                checkInStatusColor: checkInStatusEnum.color,
                                                checkOutStatusColor: checkOutStatusColorValue
                                            )
                                        }
                                    }
                                }
                                .padding(.horizontal)
                            }
                            .frame(maxHeight: geometry.size.height * 1)
                            .scrollIndicators(.hidden)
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
