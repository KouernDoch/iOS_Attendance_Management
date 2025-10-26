import SwiftUI

struct StudentAttendenceView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @StateObject private var viewModel = AttendanceViewModel()
    @State private var userRoles: UserRoles = .student
    @State private var isPresented: Bool = false
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    
    var body: some View {
        NavigationStack{
            GeometryReader { geometry in
                ZStack {
                    VStack(spacing: 20) {
                        // Header Section
                        HeaderComponentView(userRoles: $userRoles, geometry: geometry)
                        
                        // Month Filter
                        VStack {
                            DateSelect { selectedMonth in
                                print("Filtering by month: \(selectedMonth)")
                            }
                        }
                        
                        // Search bar (only for admin)
                        if userRoles == .admin {
                            HStack {
                                TextField(languageManager.localizedString(forKey: "search_anything"), text: $viewModel.searchText)
                                    .padding(15)
                                    .font(.custom(languageManager.getFont(), size: geometry.size.width*0.04))
                                    .padding(.leading, 30)
                                    .background(Color.white)
                                    .cornerRadius(25)
                                    .padding(.horizontal)
                                    .overlay(
                                        HStack {
                                            Image(systemName: "magnifyingglass")
                                                .foregroundColor(Color.gray)
                                                .padding(.leading, 30)
                                            Spacer()
                                        }
                                    )
                                Spacer()
                                
                                Button(action : {
                                    isPresented.toggle()
                                }){
                                    Image(colorScheme == .light ? "Filter" : "BlueFilter")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: geometry.size.width * 0.05)
                                        .padding(.trailing)
                                }
                                .sheet(isPresented: $isPresented) {
                                    AdminSheetView(geometry: geometry)
                                        .presentationDetents([.height(geometry.size.height*0.78)])
                                        .presentationDragIndicator(.visible)
                                }
                            }
                        }
                        
                        VStack(alignment: .leading, spacing: 15) {
                            HStack {
                                Text(languageManager.localizedString(forKey: "list_attendance"))
                                    .font(.custom(languageManager.getFont(),
                                                  size: geometry.size.width * 0.047))
                                Spacer()
                                if userRoles == .student || userRoles == .staff {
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
                                        Image("Filter")
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: geometry.size.width * 0.05)
                                    }
                                }
                            }
                            .padding(.horizontal)
                            
                            ScrollView {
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
                                .padding(.horizontal)
                            }
                            .frame(maxHeight: geometry.size.height * 1)
                        }
                    }
                }
            }
            .onChange(of: viewModel.searchText) { oldValue, newValue in
                viewModel.updateSearchText(newValue)
            }
        }
    }
}

#Preview {
    StudentAttendenceView()
        .environmentObject(LanguageManager.shared)
}
