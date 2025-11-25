import SwiftUI

struct ScheduleView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    @StateObject private var scheduleViewModel = ScheduleViewModel()
    @State private var selectedSchedule: ScheduleItem?
    
    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                ZStack {
                    Color(colorScheme == .light ? Color.background : Color.clear)
                        .ignoresSafeArea(.all)
                    VStack {
                        HeaderComponentView(userRoles: $scheduleViewModel.userRole, geometry: geometry)
                        VStack(alignment: .leading, spacing: 15) {
                            ScrollView {
                                VStack(spacing: 15) {
                                    DateSelect { selectedMonth in
                                        print("Filtering by month: \(selectedMonth)")
                                        let currentYear = Calendar.current.component(.year, from: Date())
                                        scheduleViewModel.getSchedule(month: selectedMonth, year: currentYear)
                                    }
                                    
                                    headerSection(geometry: geometry)
                                    contentSection()
                                }
                            }
                            .frame(maxHeight: geometry.size.height)
                        }
                    }
                }
                .scrollIndicators(.hidden)
            }
            .overlay(alignment: .bottomTrailing) {
                overlaySection()
            }
            .alert(languageManager.localizedString(forKey: "success"),
                   isPresented: $scheduleViewModel.showSuccessAlert) {
                Button(languageManager.localizedString(forKey: "ok"), role: .cancel) { }
            } message: {
                Text(scheduleViewModel.successMessage)
            }
        }
        .onAppear {
            scheduleViewModel.checkAndResetIfNeeded()
            if scheduleViewModel.schedules.isEmpty && !scheduleViewModel.isLoading {
                let currentMonth = Calendar.current.component(.month, from: Date())
                let currentYear = Calendar.current.component(.year, from: Date())
                scheduleViewModel.getSchedule(month: currentMonth, year: currentYear)
            }
        }
        .refreshable {
            let currentMonth = Calendar.current.component(.month, from: Date())
            let currentYear = Calendar.current.component(.year, from: Date())
            scheduleViewModel.getSchedule(month: currentMonth, year: currentYear)
        }
        .navigationDestination(item: $selectedSchedule) { schedule in
            ScheduleDetailView(
                role: UserRoles.admin,
                schedule: schedule,
                scheduleViewModel: scheduleViewModel
            )
        }
    }
    
    @ViewBuilder
    private func headerSection(geometry: GeometryProxy) -> some View {
        HStack {
            Text(languageManager.localizedString(forKey: "schedule_list"))
                .font(.custom(languageManager.getFont(),
                              size: geometry.size.width * 0.047))
            Spacer()
            
            Menu {
                menuContent()
            } label: {
                Image(colorScheme == .dark ? "WhiteFilter" : "Filter")
                    .resizable()
                    .scaledToFit()
                    .frame(width: geometry.size.width * 0.05)
            }
        }
        .padding(.horizontal)
    }
    
    @ViewBuilder
    private func menuContent() -> some View {
        ForEach(scheduleViewModel.filterDate, id: \.self) { date in
            Button(action: {
                scheduleViewModel.toggle(date)
            }) {
                HStack {
                    Text(date)
                    Spacer()
                    Image(systemName: scheduleViewModel.selectedFilterDate.contains(date) ? "checkmark.square.fill" : "square")
                        .foregroundColor(scheduleViewModel.selectedFilterDate.contains(date) ? .blue : .gray)
                }
            }
        }
    }
    
    @ViewBuilder
    private func contentSection() -> some View {
        if let error = scheduleViewModel.errorMessage {
            VStack(spacing: 10) {
                Image(systemName: "exclamationmark.triangle")
                    .font(.system(size: 40))
                    .foregroundColor(.red)
                Text(error)
                    .font(.body)
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            .frame(maxWidth: .infinity, alignment: .center)
            .padding()
        } else if scheduleViewModel.isLoading {
            ProgressView()
        } else {
            scheduleListSection()
        }
    }
    
    @ViewBuilder
    private func scheduleListSection() -> some View {
        let filteredSchedules = scheduleViewModel.filteredSchedules
        
        if filteredSchedules.isEmpty {
            VStack(spacing: 10) {
                Image(systemName: "calendar.badge.exclamationmark")
                    .font(.system(size: 40))
                    .foregroundColor(.gray)
                Text("No schedules found")
                    .font(.body)
                    .foregroundColor(.gray)
            }
            .frame(maxWidth: .infinity, alignment: .center)
            .padding()
        } else {
            if scheduleViewModel.isLoading {
                VStack(spacing : 10) {
                    ForEach(1...5, id: \.self) { schedule in
                        ScheduleSkeletonCard()
                    }
                }
                .padding(.horizontal)
                .padding(.bottom,10)
            } else {
                VStack(spacing: 10) {
                    ForEach(filteredSchedules, id: \.standbyInstructorID) { schedule in
                        Button(action: {
                            selectedSchedule = schedule
                        }) {
                            ScheduleCard(
                                instructorName: schedule.instructor.first?.fullName ?? "Unknown",
                                shift: scheduleViewModel.parseShift(from: schedule.startTime),
                                startTime: schedule.startTime,
                                endTime: schedule.endTime,
                                weekdayType: schedule.isWeekday ? .Weekday : .Weekend,
                                duration: schedule.duration ?? "0:00",
                                status: scheduleViewModel.parseStatus(from: schedule.status)
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.horizontal)
                .padding(.bottom,10)
            }
        }
    }
    
    @ViewBuilder
    private func overlaySection() -> some View {
        ZStack(alignment: .bottomTrailing) {
            if scheduleViewModel.isPopup {
                Color(.gray).opacity(0.5)
                    .ignoresSafeArea(.all)
            }
            UploadButton(scheduleViewModel: scheduleViewModel)
                .offset(y: 35)
        }
    }
}
