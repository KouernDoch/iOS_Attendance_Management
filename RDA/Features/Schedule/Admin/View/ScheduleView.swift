import SwiftUI

struct ScheduleView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    @StateObject private var scheduleViewModel = ScheduleViewModel()
    
    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                let _ = scheduleViewModel.checkAndResetIfNeeded()
                ZStack {
                    Color(colorScheme == .light ? Color.background : Color.clear)
                        .ignoresSafeArea(.all)
                    
                    VStack(spacing: 20) {
                        HeaderComponentView(userRoles: $scheduleViewModel.userRole, geometry: geometry)
                        
                        VStack(alignment: .leading, spacing: 15) {
                            ScrollView {
                                VStack {
                                    DateSelect { selectedMonth in
                                        print("Filtering by month: \(selectedMonth)")
                                    }
                                }
                                
                                headerSection(geometry: geometry)
                                
                                contentSection()
                            }
                            .frame(maxHeight: geometry.size.height * 1)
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
            .onAppear {
                scheduleViewModel.checkAndResetIfNeeded()
            }
        }
        .task {
            await scheduleViewModel.getSchedule()
        }
    }
    
    // MARK: - Subviews
    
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
            ErrorMessage(message: error)
        } else if scheduleViewModel.isLoading {
            ProgressView()
        } else {
            scheduleListSection()
        }
    }
    
    @ViewBuilder
    private func scheduleListSection() -> some View {
        if let items = scheduleViewModel.adminSchedule?.payload?.items {
            VStack(spacing: 10) {
                ForEach(items, id: \.standbyInstructorID) { schedule in
                    ScheduleCard(instructorName: "instructor name", shift: .Evening, startTime: "", endTime: "", weekdayType: .Weekend, duration: "", status: .Completed)
                }
            }
            .padding(.horizontal)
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
