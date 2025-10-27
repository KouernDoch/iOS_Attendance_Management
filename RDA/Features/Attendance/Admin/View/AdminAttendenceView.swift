import SwiftUI
import Foundation

struct AdminAttendenceView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @StateObject private var viewModel = AttendanceViewModel()
    @State private var userRoles: UserRoles = .admin
    @State private var isPresented: Bool = false
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    
    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                VStack(spacing: 0) {
                    HeaderComponentView(userRoles: $userRoles, geometry: geometry)
                    
                    List {
                        DateSelect { selectedMonth in
                            print("Filtering by month: \(selectedMonth)")
                        }
                        .frame(height: 100)
                        .listRowInsets(EdgeInsets())
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        
                        if userRoles == .admin {
                            HStack {
                                ZStack(alignment: .leading) {
                                    if viewModel.searchText.isEmpty {
                                        Text(languageManager.localizedString(forKey: "search_anything"))
                                            .foregroundColor(colorScheme == .dark ? .white.opacity(0.7) : .gray)
                                            .padding(.leading, 60)
                                            .font(.custom(languageManager.getFont(),
                                                          size: geometry.size.width * 0.04))
                                            .zIndex(1)
                                    }
                                    
                                    HStack {
                                        Image(systemName: "magnifyingglass")
                                            .foregroundColor(.gray)
                                            .padding(.leading, 20)
                                        
                                        TextField("", text: $viewModel.searchText)
                                            .font(.custom(languageManager.getFont(),
                                                          size: geometry.size.width * 0.04))
                                            .foregroundColor(colorScheme == .dark ? .white : .black)
                                            .padding(15)
                                    }
                                    .background(
                                        RoundedRectangle(cornerRadius: 25)
                                            .fill(colorScheme == .light ? Color.white : Color(.systemGray6))
                                            .shadow(color: .black.opacity(0.09), radius: 1, x: 0, y: 0)
                                    )
                                }
                                .padding(.horizontal)
                                
                                Button(action: {
                                    isPresented.toggle()
                                }) {
                                    Image(colorScheme == .light ? "Filter" : "BlueFilter")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: geometry.size.width * 0.05)
                                        .padding(.trailing)
                                }
                                .sheet(isPresented: $isPresented) {
                                    AdminSheetView(geometry: geometry)
                                        .presentationDetents([.height(geometry.size.height * 0.78)])
                                        .presentationDragIndicator(.visible)
                                }
                                
                                Spacer()
                            }
                            .padding(.vertical)
                            .listRowInsets(EdgeInsets())
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                        }
                        
                        HStack {
                            Text(languageManager.localizedString(forKey: "list_attendance"))
                                .font(.custom(languageManager.getFont(),
                                              size: geometry.size.width * 0.047))
                            Spacer()
                        }
                        .padding(.horizontal)
                        .listRowInsets(EdgeInsets())
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        
                        ForEach(viewModel.filteredAttendanceData, id: \.id) { attendance in
                            AdminAttendanceCard(
                                date: attendance.date,
                                checkInTime: viewModel.formatCheckInTime(attendance.checkInTime),
                                checkInStatus: attendance.checkInStatus.text,
                                checkOutTime: attendance.checkOutTime != nil && attendance.checkOutTime != "00:00"
                                    ? viewModel.formatCheckOutTime(attendance.checkOutTime!)
                                    : "00:00 PM",
                                checkOutStatus: attendance.checkOutStatus.text,
                                color: attendance.checkInStatus.color
                            )
                            .padding(.horizontal)
                            .padding(.bottom )
                            .swipeActions(edge: .leading, allowsFullSwipe: true) {
                                Button {} label: {
                                    Text(languageManager.localizedString(forKey: "check_in"))
                                }
                                .foregroundColor(Color.prime)
                                .tint(Color.prime.opacity(0.3))
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button {} label: {
                                    Text(languageManager.localizedString(forKey: "check_out"))
                                }
                                .tint(Color.error.opacity(0.3))
                            }
                            .listRowInsets(EdgeInsets())
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                        }
                    }
                    .scrollIndicators(.hidden)
                    .listStyle(.plain)
                }
            }
            .onChange(of: viewModel.searchText) { _, newValue in
                viewModel.updateSearchText(newValue)
            }
        }
    }
}

#Preview {
    AdminAttendenceView()
        .environmentObject(LanguageManager.shared)
}
