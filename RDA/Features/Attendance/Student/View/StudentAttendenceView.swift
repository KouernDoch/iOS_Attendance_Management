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
                                    .padding(.vertical)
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
                                .padding()

                                
                                LazyVStack(spacing: 12) {
                                    ForEach(studentViewModel.filteredAttendanceData, id: \.id) { attendance in
                                        StudentAttendanceCard(
                                            date: studentViewModel.formatDate(attendance.date),
                                            checkInTime: studentViewModel.formatCheckInTime(attendance.checkInTime),
                                            checkInStatus: attendance.checkInStatus.text,
                                            checkOutTime: attendance.checkOutTime != nil && attendance.checkOutTime != "00:00"
                                            ? studentViewModel.formatCheckOutTime(attendance.checkOutTime!)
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
            }
        }
    }
}

#Preview {
    StudentAttendenceView()
        .environmentObject(LanguageManager.shared)
}
