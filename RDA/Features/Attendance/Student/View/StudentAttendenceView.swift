import SwiftUI

struct StudentAttendenceView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @StateObject private var studentViewModel = StudentAttendanceViewModel()
    @State private var userRoles: UserRoles = .student
    @State private var isPresented: Bool = false
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    
    var body: some View {
        NavigationStack{
            GeometryReader { geometry in
                ZStack {
                    VStack {
                        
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
                                        ForEach(studentViewModel.filterOptions, id: \.self) { status in
                                            Button(action: {
                                                studentViewModel.toggleFilter(status)
                                            }, label: {
                                                HStack {
                                                    Text(languageManager.localizedString(forKey: status.localizedKey))
                                                    Spacer()
                                                    Image(systemName: studentViewModel.isFilterSelected(status) ? "checkmark.square.fill" : "square")
                                                        .foregroundColor(studentViewModel.isFilterSelected(status) ? .blue : .gray)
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
                                    if let data = studentViewModel.studentPayload?.items {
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
                                                checkInTime: studentViewModel.formatCheckInTime(da.checkIn ?? "00:00"),
                                                checkInStatus: checkInStatusText,
                                                checkOutTime: studentViewModel.formatCheckOutTime(da.checkOut ?? "00:00"),
                                                checkOutStatus: checkOutStatusText,
                                                color: color,
                                                checkInStatusColor: checkInStatusEnum.color,
                                                checkOutStatusColor: checkOutStatusColorValue
                                            )
                                        }
                                    }
                                }
                            }
                            .frame(maxHeight: geometry.size.height * 1)
                            .scrollIndicators(.hidden)
                        }
                    }
                }
            }
        }
        .task {
            await studentViewModel.ownAttendance()
        }
    }
}

#Preview {
    StudentAttendenceView()
        .environmentObject(LanguageManager.shared)
}
