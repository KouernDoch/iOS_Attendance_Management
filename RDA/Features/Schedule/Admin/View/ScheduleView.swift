import SwiftUI

struct ScheduleView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    @StateObject private var scheduleViewModel = ScheduleViewModel()
    
    @State private var userRoles: UserRoles = .admin
    
    let filterDate = ["Weekday", "Weekend"]
    @State private var selectedFilterDate: Set<String> = []
    @State private var isPopup: Bool = false
    @State var isShowDownlaod: Bool = false
    
    func toggle(_ item: String){
        if selectedFilterDate.contains(item){
            selectedFilterDate.remove(item)
        }else{
            selectedFilterDate.insert(item)
        }
    }

    var body: some View {
        NavigationStack{
            GeometryReader { geometry in
                ZStack {
                    Color(colorScheme == .light ? Color.background : Color.clear)
                        .ignoresSafeArea(.all)
                    
                    VStack(spacing: 20) {
                        HeaderComponentView(userRoles: $userRoles, geometry: geometry)
                        
                            VStack(alignment: .leading, spacing: 15) {
                                ScrollView {
                                    // month filter
                                    VStack {
                                        DateSelect { selectedMonth in
                                            print("Filtering by month: \(selectedMonth)")
                                        }
                                    }
                                    
                                    // scheduel filter
                                    HStack {
                                        Text(languageManager.localizedString(forKey: "Schedule List"))
                                            .font(.custom(languageManager.getFont(),
                                                          size: geometry.size.width * 0.047))
                                        Spacer()
                                        Menu{
                                            ForEach(filterDate, id: \.self) { date in
                                                Button(action: {
                                                    toggle(date)
                                                }, label: {
                                                    HStack {
                                                        Text(date)
                                                        Spacer()
                                                        Image(systemName: selectedFilterDate.contains(date) ? "checkmark.square.fill" : "square")
                                                            .foregroundColor(selectedFilterDate.contains(date) ? .blue : .gray)
                                                    }
                                                })
                                            }
                                        }
                                        label: {
                                            Image("Filter")
                                                .resizable()
                                                .scaledToFit()
                                                .frame(width: geometry.size.width * 0.05)
                                        }
                                    }
                                    .padding()

                                    // schedule card
                                    LazyVStack(spacing: 12) {
                                        ForEach(scheduleViewModel.shedules) { schedule in
                                            ScheduleCard(instructorName: schedule.instructorName, shift: schedule.shift, startTime: schedule.startTime, endTime: schedule.endTime, weekdayType: schedule.weekdayType, duration: schedule.duration, status: schedule.status)
                                        }
                                    }
                                    .padding(.horizontal)
                                }
                                .frame(maxHeight: geometry.size.height * 1)
                            }
                        }
                    }
//                .onChange(of: viewModel.searchText) { oldValue, newValue in
//                    viewModel.updateSearchText(newValue)
//                }
            }
            .overlay(alignment: .bottomTrailing){
                ZStack(alignment: .bottomTrailing){
                    if isPopup{
                        Color(.gra).opacity(0.5)
                            .ignoresSafeArea(.all)
                    }
                    UploadButton(
                        isPopup: $isPopup,
                        isShowDownlaod: $isShowDownlaod
                    )
                    .offset(y: 35)
                }
            }
        }
    }
}

#Preview {
    ScheduleView()
        .environmentObject(LanguageManager.shared)
}
