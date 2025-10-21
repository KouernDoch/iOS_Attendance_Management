//
//  RequestView.swift
//  
//
//  Created by Eang Kimlong on 10/21/25.
//

import SwiftUI
import Foundation

struct RequestView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    var role: UserRoles
    var body: some View {
        GeometryReader { geo in
            NavigationStack {
                ZStack {
                    Color(colorScheme == .light ? Color.background : Color.clear)
                        .ignoresSafeArea(.all)
                    VStack{
                        if role == .admin{
                            AdminRequestView()
                        }
                        if role == .student{
                            StudentRequestView()
                        }
                        if role == .staff{
                            StaffRequestView()
                        }
                    }
                }
            }
        }
    }
}


#Preview {
    //ContentView()
    RequestView(role: UserRoles.student)
        .environmentObject(LanguageManager.shared)
}
