import SwiftUI

struct UserDataExample: View {
    @StateObject private var authViewModel = AuthViewModel()
    @State private var userData: CurrentUser?

    
    var body: some View {
        VStack(spacing: 20) {
            Text("User Data from UserDefaults")
                .font(.title2)
                .fontWeight(.bold)
            Button("Logout"){
                authViewModel.logout()
            }
            
            Button("Load User Data from UserDefaults") {
                loadUserData()
            }
            .buttonStyle(.borderedProminent)
            
            if let user = userData {
                VStack(alignment: .leading, spacing: 12) {
                    Text("User Information")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    UserInfoRow(title: "Name", value: user.fullName)
                    UserInfoRow(title: "Email", value: user.email)
                    UserInfoRow(title: "Role", value: user.userInfo.role.capitalized)
                    UserInfoRow(title: "University", value: user.userInfo.university)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
            } else {
                Text("No user data found in UserDefaults")
                    .foregroundColor(.secondary)
            }
            
            // Show individual data pieces
            VStack(alignment: .leading, spacing: 8) {
                Text("Individual Data Pieces:")
                    .font(.headline)
                
                Text("Full Name: \(authViewModel.getUserFullName() ?? "Not found")")
                Text("Email: \(authViewModel.getUserEmail() ?? "Not found")")
                Text("Role: \(authViewModel.getUserRole() ?? "Not found")")
                Text("University: \(authViewModel.getUserUniversity() ?? "Not found")")
                Text("Has Data: \(authViewModel.hasUserDataInDefaults() ? "Yes" : "No")")
            }
            .font(.caption)
            .foregroundColor(.secondary)
            .padding()
            .background(Color(.systemGray5))
            .cornerRadius(8)
        }
        .padding()
        .onAppear {
            loadUserData()
        }
    }
    
    private func loadUserData() {
        userData = authViewModel.getCurrentUserFromDefaults()
    }
}

struct UserInfoRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title + ":")
                .fontWeight(.medium)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.regular)
        }
    }
}

#Preview {
    UserDataExample()
}




