import SwiftUI
import Foundation

struct RequestView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    
    @State private var tabname: String = "Leave"
    let tabNames: [String] = ["Leave", "Permission", "Overtime"]
    @State private var isPopup: Bool = false
    @State private var showOvertimeRequest = false
    @State private var showLeaveRequest = false
    @State private var showPermissionRequest = false
    @State private var showFullScreen = false
    var role: String?
    var body: some View {
        GeometryReader { geo in
            NavigationStack {
                ZStack {
                    Color(colorScheme == .light ? Color.background : Color.clear)
                        .ignoresSafeArea(.all)
                    
                    VStack(spacing: 16) {
                        HStack(spacing: 10){
                            ForEach(tabNames, id: \.self){ item in
                                CustomTab(tabState: $tabname, tabName: item)
                            }

                        }
                        .padding(4)
                        .background(Color("Background"))
                        .cornerRadius(12)
                        .shadow(radius: 3)
                        
                        ScrollView(.vertical, showsIndicators: false){
                            LazyVStack(spacing: 16){ // Use LazyVStack for better performance
                                ForEach(0..<10){ _ in
                                    NavigationLink(
                                        destination: LeaveDetailRequestView()
                                    ){
                                        CustomRequestCard()
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    .overlay(alignment: .bottomTrailing){
                        PopupButton(
                            isPopup: $isPopup,
                            showOvertimeRequest: $showOvertimeRequest,
                            showLeaveRequest: $showLeaveRequest,
                            showPermissionRequest: $showPermissionRequest,
                            role: role ?? "staff"
                        )
                    }
                }
            }
        }
    }
}


#Preview {
    //ContentView()
    RequestView()
        .environmentObject(LanguageManager.shared)
}
