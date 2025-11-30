import SwiftUI
import Foundation

struct FormDownloadExcell: View {
    @State private var selectedRole: String = "STUDENT"
    @State private var selectedClass: ClassModel? = nil
    @State private var selectedMonth: Int = Calendar.current.component(.month, from: Date())
    @State private var selectedStatus: ExportStatus = .all
    @StateObject private var viewModel = ExportExcelViewModel()
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                roleSelectionSection
                
                HStack(spacing: 16) {
                    monthPickerSection
                    
                    // Only show class dropdown if STUDENT is selected
                    if selectedRole == "STUDENT" {
                        classDropdown
                    }
                }
                
                statusDropdown
                
                // Error message
                if let errorMessage = viewModel.errorMessage {
                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.red)
                        Text(errorMessage)
                            .font(.custom(LanguageManager.shared.getFont(), size: 14))
                            .foregroundColor(.red)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(8)
                }
                
                // Success message
                if let successMessage = viewModel.successMessage {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                        Text(successMessage)
                            .font(.custom(LanguageManager.shared.getFont(), size: 14))
                            .foregroundColor(.green)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(8)
                }
                
                exportButton
            }
            .padding(20)
            .frame(maxWidth: .infinity)
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .stroke(colorScheme == .dark ? Color.gray.opacity(0.5) : Color.clear, lineWidth: 2)
            }
            .background(colorScheme == .dark ? Color.clear : Color.white)
            .cornerRadius(16)
            .shadow(radius: 0.4)
        }
        .sheet(isPresented: $viewModel.showShareSheet) {
            if let fileURL = viewModel.fileURL {
                ShareSheet(items: [fileURL])
            }
        }
        .task {
            // Fetch classes when view appears
            await viewModel.fetchClasses()
        }
        .onChange(of: selectedRole) { oldValue, newValue in
            if newValue == "STAFF" {
                selectedClass = nil
            }
        }
    }
    
    private var roleSelectionSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(LanguageManager.shared.localizedString(forKey: "role_of_user"))
                .font(.custom(LanguageManager.shared.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                .fontWeight(.medium)
                .padding(.bottom, 10)
                .foregroundColor(colorScheme == .dark ? Color.white : Color.black)
            
            HStack(spacing: 10) {
                RoleButton(
                    title: LanguageManager.shared.localizedString(forKey: "student"),
                    isSelected: selectedRole == "STUDENT"
                ) {
                    selectedRole = "STUDENT"
                }
                RoleButton(
                    title: LanguageManager.shared.localizedString(forKey: "staff"),
                    isSelected: selectedRole == "STAFF"
                ) {
                    selectedRole = "STAFF"
                }
            }
        }
    }
    
    private var monthPickerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(LanguageManager.shared.localizedString(forKey: "month"))
                .font(.custom(LanguageManager.shared.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                .fontWeight(.medium)
                .foregroundColor(colorScheme == .dark ? Color.white : Color.black)
            
            Menu {
                ForEach(1...12, id: \.self) { month in
                    Button(monthName(month)) {
                        selectedMonth = month
                    }
                }
            } label: {
                DropdownLabel(title: monthName(selectedMonth))
            }
        }
    }
    
    private var classDropdown: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(LanguageManager.shared.localizedString(forKey: "class"))
                .font(.custom(LanguageManager.shared.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                .fontWeight(.medium)
                .foregroundColor(colorScheme == .dark ? Color.white : Color.black)
            
            Menu {
                if viewModel.isLoadingClasses {
                    Button("Loading...") { }
                        .disabled(true)
                } else if viewModel.classes.isEmpty {
                    Button("No classes available") { }
                        .disabled(true)
                } else {
                    Button(LanguageManager.shared.localizedString(forKey: "all")) {
                        selectedClass = nil
                    }
                    Divider()
                    ForEach(viewModel.classes, id: \.id) { classItem in
                        Button(classItem.name) {
                            selectedClass = classItem
                        }
                    }
                }
            } label: {
                HStack {
                    if viewModel.isLoadingClasses {
                        ProgressView()
                            .scaleEffect(0.7)
                        Text("Loading...")
                            .font(.custom(LanguageManager.shared.getFont(), size: 15))
                            .foregroundColor(.gray)
                    } else {
                        DropdownLabel(title: selectedClass?.name ?? LanguageManager.shared.localizedString(forKey: "all"))
                    }
                }
            }
            .disabled(viewModel.isLoadingClasses)
        }
    }
    
    private var statusDropdown: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(LanguageManager.shared.localizedString(forKey: "status"))
                .font(.custom(LanguageManager.shared.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                .fontWeight(.medium)
                .foregroundColor(colorScheme == .dark ? Color.white : Color.black)
            
            Menu {
                ForEach(ExportStatus.allCases) { status in
                    Button(LanguageManager.shared.localizedString(forKey: status.localizedKey)) {
                        selectedStatus = status
                    }
                }
            } label: {
                DropdownLabel(title: LanguageManager.shared.localizedString(forKey: selectedStatus.localizedKey))
            }
        }
    }
    
    private var exportButton: some View {
        VStack {
            Button(action: {
                viewModel.clearMessages()
                
                // Determine status parameter
                let statusParam = selectedStatus == .all ? nil : selectedStatus.rawValue
                
                Task {
                    await viewModel.exportExcel(
                        month: selectedMonth,
                        role: selectedRole,
                        classId: selectedClass?.id,
                        status: statusParam
                    )
                }
            }) {
                HStack {
                    if viewModel.isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.8)
                    }
                    Label(
                        LanguageManager.shared.localizedString(forKey: "export_as_excel"),
                        systemImage: "chart.bar.doc.horizontal"
                    )
                    .font(.custom(LanguageManager.shared.getFont(), size: 16))
                    .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(viewModel.isLoading ? Color.green.opacity(0.6) : Color.green)
                .foregroundColor(.white)
                .cornerRadius(15)
            }
            .disabled(viewModel.isLoading)
            .padding(.top, 10)
        }
    }
    
    private func monthName(_ month: Int) -> String {
        let dateFormatter = DateFormatter()
        return dateFormatter.monthSymbols[month - 1]
    }
}

struct RoleButton: View {
    var title: String
    var isSelected: Bool
    var action: () -> Void
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    
    var body: some View {
        Button(action: action) {
            HStack {
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 14))
                }
                Text(title)
                    .font(.custom(LanguageManager.shared.getFont(), size: 16))
                    .fontWeight(.medium)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(isSelected ? Color.blue.opacity(0.1) : (colorScheme == .dark ? Color.gray.opacity(0.2) : Color.white))
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(isSelected ? Color.blue : Color.gray.opacity(0.3), lineWidth: 1)
            )
            .cornerRadius(10)
        }
        .foregroundColor(isSelected ? .blue : (colorScheme == .dark ? .white : .black))
    }
}

struct DropdownLabel: View {
    var title: String
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    
    var body: some View {
        HStack {
            Text(title)
                .font(.custom(LanguageManager.shared.getFont(), size: 15))
                .foregroundColor(colorScheme == .dark ? .white : .gray)
                .fontWeight(.medium)
            Spacer()
            Image(systemName: "chevron.down")
                .font(.system(size: 12))
                .foregroundColor(.gray)
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(8)
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    FormDownloadExcell()
}
