import SwiftUI
import Foundation

struct AdminAttendenceView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @StateObject private var adminViewModel = AdminAttendanceViewModel()
    @State private var userRoles: UserRoles = .admin
    @State private var isPresented: Bool = false
    @State private var showAlert = false
    @State private var selectedAttendanceID: UUID? = nil
    @State private var isCheckInAction = true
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
                                    if adminViewModel.searchText.isEmpty {
                                        Text(languageManager.localizedString(forKey: "search_anything"))
                                            .foregroundColor(colorScheme == .dark ? .white.opacity(0.7) : .gray)
                                            .padding(.leading, 62)
                                            .font(.custom(languageManager.getFont(),
                                                          size: geometry.size.width * 0.04))
                                            .zIndex(1)
                                    }
                                    
                                    HStack {
                                        Image(systemName: "magnifyingglass")
                                            .foregroundColor(.gray)
                                            .padding(.leading, 20)
                                        
                                        TextField("", text: $adminViewModel.searchText)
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
                                
                                Image(colorScheme == .light ? "Filter" : "BlueFilter")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: geometry.size.width * 0.05)
                                    .padding(.trailing)
                                    .onTapGesture {
                                        isPresented = true
                                    }
                            }
                            .sheet(isPresented: $isPresented) {
                                AdminSheetView(geometry: geometry)
                                    .presentationDetents([.height(geometry.size.height * 0.78)])
                                    .presentationDragIndicator(.visible)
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
                        
                        ForEach(adminViewModel.filteredAttendanceData, id: \.id) { attendance in
                            AdminAttendanceCard(
                                fullName: attendance.fullName,
                                date: attendance.date,
                                checkInTime: adminViewModel.formatCheckInTime(attendance.checkInTime),
                                checkInStatus: attendance.checkInStatus.text,
                                checkOutTime: attendance.checkOutTime != nil && attendance.checkOutTime != "00:00"
                                    ? adminViewModel.formatCheckOutTime(attendance.checkOutTime!)
                                    : "00:00 PM",
                                checkOutStatus: attendance.checkOutStatus.text,
                                color: attendance.checkInStatus.color
                            )
                            .padding(.horizontal)
                            .padding(.bottom)
                            .swipeActions(edge: .leading, allowsFullSwipe: true) {
                                if attendance.checkInStatus.text.contains("Miss") {
                                    Button {
                                        selectedAttendanceID = attendance.id
                                        isCheckInAction = true
                                        showAlert = true
                                    } label: {
                                        Text(languageManager.localizedString(forKey: "check_in"))
                                    }
                                    .tint(Color.prime)
                                }
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                if attendance.checkOutStatus.text.contains("Miss") {
                                    Button {
                                        selectedAttendanceID = attendance.id
                                        isCheckInAction = false
                                        showAlert = true
                                    } label: {
                                        Text(languageManager.localizedString(forKey: "check_out"))
                                    }
                                    .tint(Color.error)
                                }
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
            .onChange(of: adminViewModel.searchText) { _, newValue in
                adminViewModel.updateSearchText(newValue)
            }
        }
        .onTapGesture {
            self.hideKeyboard()
        }
        .alert(isPresented: $showAlert) {
            Alert(
                title: Text(languageManager.localizedString(forKey: "confirm_action")),
                message: Text("Are your sure to change to \(isCheckInAction ? "check-in" : "check-out") status"),
                primaryButton: .default(Text(languageManager.localizedString(forKey: "confirm"))) {
                    if let id = selectedAttendanceID {
                        if isCheckInAction {
                            adminViewModel.updateCheckInTime(for: id, to: "08:00")
                        } else {
                            adminViewModel.updateCheckOutTime(for: id, to: "17:00")
                        }
                    }
                },
                secondaryButton: .cancel()
            )
        }
    }
}

#Preview {
    AdminAttendenceView()
        .environmentObject(LanguageManager.shared)
}
