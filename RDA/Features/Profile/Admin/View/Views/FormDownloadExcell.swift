import SwiftUI
import Foundation

struct FormDownloadExcell : View {
    @State private var selectedRole = "Student"
    @State private var selectedClass = "PVH"
    @State private var selectedType = "Attendance"
    @State private var selectedStatus = "Present"
    @State private var selectedDate = Date()
    @State private var showPicker = false
    @Environment(\.colorScheme) var colorScheme : ColorScheme
    
    var body: some View {
        VStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Role Of User")
                    .font(.headline)
                    .fontWeight(.medium)
                    .padding(.bottom,10)
                    .foregroundColor(colorScheme == .dark ? Color.white : Color.black)
                
                HStack(spacing: 10) {
                    RoleButton(title: "Student", isSelected: selectedRole == "Student") {
                        selectedRole = "Student"
                    }
                    RoleButton(title: "Staff", isSelected: selectedRole == "Staff") {
                        selectedRole = "Staff"
                    }
                }
            }
            HStack(spacing: 16) {
                VStack(alignment: .leading) {
                    Text("Class")
                        .font(.headline)
                        .fontWeight(.medium)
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
                VStack(alignment: .leading) {
                    Text("Type")
                        .font(.headline)
                        .fontWeight(.medium)
                    Menu {
                        Button("Attendance") { selectedType = "Attendance" }
                        Button("Leave") { selectedType = "Leave" }
                        Button("Permission") { selectedType = "Permission" }
                    } label: {
                        DropdownLabel(title: selectedType)
                    }
                }
            }
            HStack(spacing: 16) {
                VStack(alignment: .leading) {
                    Text("Date")
                            .font(.subheadline)
                            .fontWeight(.medium)
                    Button(action: {
                        showPicker = true
                    }){
                        Text("Select Date")
                            .foregroundStyle(.gra)
                        Spacer()
                            Image(systemName: "calendar")
                                .foregroundColor(.gray)
                                .frame(width: 20,height: 20)
                        }
                        .padding()
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(8)
                }
                .popover(isPresented: $showPicker, attachmentAnchor: .point(.topLeading)) {
                    VStack{
                        DatePicker(
                            "Select Date",
                            selection: $selectedDate,
                            displayedComponents: .date
                        )
                        .labelsHidden()
                        .datePickerStyle(.graphical)
                    }
                    .frame(width: 350)
                    .presentationCompactAdaptation(.popover)
                }
                VStack(alignment: .leading) {
                    Text("Status")
                        .font(.headline)
                        .fontWeight(.medium)
                    Menu {
                        Button("Present") { selectedStatus = "Present" }
                        Button("Absent") { selectedStatus = "Absent" }
                        Button("Late") { selectedStatus = "Late" }
                    } label: {
                        DropdownLabel(title: selectedStatus)
                    }
                }
            }
            // export button
            Button(action: {
                
            }) {
                Label("Export as excel", systemImage: "chart.bar.doc.horizontal")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.success)
                    .foregroundColor(.white)
                    .cornerRadius(15)
            }
            .padding(.top, 10)
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(colorScheme == .dark ? Color.clear : Color.white)
        
        .overlay {
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.gray.opacity(0.5), lineWidth: 2)
        }
        .cornerRadius(20)
        .shadow(radius: 5)
    }
}

struct RoleButton: View {
    var title: String
    var isSelected: Bool
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                if isSelected {
                    Image(systemName: "checkmark")
                }
                Text(title)
                    .font(.headline)
                    .fontWeight(.medium)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(isSelected ? Color.blue.opacity(0.1) : Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(isSelected ? Color.blue : Color.gray.opacity(0.3), lineWidth: 1)
            )
            .cornerRadius(10)
        }
        .foregroundColor(isSelected ? .blue : .black)
    }
}

struct DropdownLabel: View {
    var title: String
    var body: some View {
        HStack {
            Text(title)
                .foregroundColor(.gra)
                .fontWeight(.medium)
                .font(.subheadline)
            Spacer()
            Image(systemName: "chevron.down")
                .foregroundColor(.gray)
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(8)
    }
}

#Preview {
    FormDownloadExcell()
}
