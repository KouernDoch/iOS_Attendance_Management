import SwiftUI

struct ScheduleView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    @StateObject private var scheduleViewModel = ScheduleViewModel()
    
    var body: some View {
        NavigationStack{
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
                                    
                                    HStack {
                                        Text(languageManager.localizedString(forKey: "schedule_list"))
                                            .font(.custom(languageManager.getFont(),
                                                          size: geometry.size.width * 0.047))
                                        Spacer()
                                        Menu{
                                            ForEach(scheduleViewModel.filterDate, id: \.self) { date in
                                                Button(action: {
                                                    scheduleViewModel.toggle(date)
                                                }, label: {
                                                    HStack {
                                                        Text(date)
                                                        Spacer()
                                                        Image(systemName: scheduleViewModel.selectedFilterDate.contains(date) ? "checkmark.square.fill" : "square")
                                                            .foregroundColor(scheduleViewModel.selectedFilterDate.contains(date) ? .blue : .gray)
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
                                    
                                    let schedulesToShow = scheduleViewModel.importedSchedules.isEmpty ? scheduleViewModel.shedules : scheduleViewModel.importedSchedules
                                    
                                    if schedulesToShow.isEmpty {
                                        EmptyCard()
                                            .frame(height: geometry.size.height * 1)
                                    } else {
                                        LazyVStack(spacing: 12) {
                                            ForEach(schedulesToShow) { schedule in
                                                ScheduleCard(instructorName: schedule.instructorName, shift: schedule.shift, startTime: schedule.startTime, endTime: schedule.endTime, weekdayType: schedule.weekdayType, duration: schedule.duration, status: schedule.status)
                                            }
                                        }
                                        .padding(.horizontal)
                                    }
                                }
                                .frame(maxHeight: geometry.size.height * 1)
                            }
                        }
                    }
                .scrollIndicators(.hidden)
            }
            .overlay(alignment: .bottomTrailing){
                ZStack(alignment: .bottomTrailing){
                    if scheduleViewModel.isPopup{
                        Color(.gra).opacity(0.5)
                            .ignoresSafeArea(.all)
                    }
                    UploadButton(scheduleViewModel: scheduleViewModel)
                    .offset(y: 35)
            }
            }
            .alert(languageManager.localizedString(forKey: "success"), isPresented: $scheduleViewModel.showSuccessAlert) {
                Button(languageManager.localizedString(forKey: "ok"), role: .cancel) { }
            } message: {
                Text(scheduleViewModel.successMessage)
            }
            .onAppear {
                scheduleViewModel.checkAndResetIfNeeded()
            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(LanguageManager.shared)
}
