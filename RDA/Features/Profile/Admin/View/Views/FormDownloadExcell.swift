import SwiftUI
import Foundation

struct FormDownloadExcell: View {
    @State private var selectedRole = "Student"
    @State private var selectedClass = "PVH"
    @State private var selectedType = "Attendance"
    @State private var selectedStatus = "Present"
    @State private var selectedDate = Date()
    @State private var showPicker = false
    @StateObject private var viewModel = ExportExcelViewModel()
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                roleSelectionSection
                
                HStack(spacing: 16) {
                    classDropdown
                    typeDropdown
                }
                
                HStack(spacing: 16) {
                    datePickerSection
                    statusDropdown
                }
                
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
            .background(colorScheme == .dark ? Color.clear : Color.white)
            .overlay {
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.gray.opacity(0.5), lineWidth: 1)
            }
            .cornerRadius(20)
            .shadow(radius: 0.4)
        }
        .sheet(isPresented: $viewModel.showShareSheet) {
            if let fileURL = viewModel.fileURL {
                ShareSheet(items: [fileURL])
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
                    isSelected: selectedRole == "Student"
                ) {
                    selectedRole = "Student"
                }
                RoleButton(
                    title: LanguageManager.shared.localizedString(forKey: "staff"),
                    isSelected: selectedRole == "Staff"
                ) {
                    selectedRole = "Staff"
                }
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
                Button("PVH") { selectedClass = "PVH" }
                Button("BTB") { selectedClass = "BTB" }
                Button("SR") { selectedClass = "SR" }
                Button("KPS") { selectedClass = "KPS" }
                Button("PP") { selectedClass = "PP" }
            } label: {
                DropdownLabel(title: selectedClass)
            }
        }
    }
    
    private var typeDropdown: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(LanguageManager.shared.localizedString(forKey: "type"))
                .font(.custom(LanguageManager.shared.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                .fontWeight(.medium)
                .foregroundColor(colorScheme == .dark ? Color.white : Color.black)
            
            Menu {
                Button(LanguageManager.shared.localizedString(forKey: "attendance")) {
                    selectedType = "Attendance"
                }
                Button(LanguageManager.shared.localizedString(forKey: "leave")) {
                    selectedType = "Leave"
                }
                Button(LanguageManager.shared.localizedString(forKey: "permission")) {
                    selectedType = "Permission"
                }
            } label: {
                DropdownLabel(title: selectedType)
            }
        }
    }
    
    private var datePickerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(LanguageManager.shared.localizedString(forKey: "date"))
                .font(.custom(LanguageManager.shared.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                .fontWeight(.medium)
                .foregroundColor(colorScheme == .dark ? Color.white : Color.black)
            
            Button(action: {
                showPicker = true
            }) {
                HStack {
                    Text(formatDate(selectedDate))
                        .font(.custom(LanguageManager.shared.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                        .foregroundColor(.gray)
                    Spacer()
                    Image(systemName: "calendar")
                        .foregroundColor(.gray)
                        .frame(width: 20, height: 20)
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(8)
            }
            .popover(isPresented: $showPicker, attachmentAnchor: .point(.topLeading)) {
                VStack {
                    DatePicker(
                        LanguageManager.shared.localizedString(forKey: "select_date"),
                        selection: $selectedDate,
                        displayedComponents: .date
                    )
                    .labelsHidden()
                    .datePickerStyle(.graphical)
                }
                .frame(width: 350)
                .presentationCompactAdaptation(.popover)
            }
        }
    }
    
    private var statusDropdown: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(LanguageManager.shared.localizedString(forKey: "status"))
                .font(.custom(LanguageManager.shared.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                .fontWeight(.medium)
                .foregroundColor(colorScheme == .dark ? Color.white : Color.black)
            
            Menu {
                Button(LanguageManager.shared.localizedString(forKey: "present")) {
                    selectedStatus = "Present"
                }
                Button(LanguageManager.shared.localizedString(forKey: "absent")) {
                    selectedStatus = "Absent"
                }
                Button(LanguageManager.shared.localizedString(forKey: "late")) {
                    selectedStatus = "Late"
                }
            } label: {
                DropdownLabel(title: selectedStatus)
            }
        }
    }
    
    private var exportButton: some View {
        VStack {
            Button(action: {
                viewModel.clearMessages()
                let month = Calendar.current.component(.month, from: selectedDate)
                Task {
                    await viewModel.exportExcel(month: month)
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
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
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

// Share Sheet for UIKit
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
