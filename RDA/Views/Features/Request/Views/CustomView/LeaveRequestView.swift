//
//  LeaveRequestView.swift
//  RDA
//
//  Created by Eang Kimlong on 10/15/25.
//

import SwiftUI
import Foundation

struct LeaveRequestView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                Text("Leave Request Form")
                    .font(.title2)
                    .bold()
                    .padding()
                
                Text("This is where you would create a leave request")
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding()
                
                Spacer()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action:{
                        dismiss()
                    }){
                       Image(systemName: "multiply")
                            .foregroundStyle(.gra)
                    }
                }
            }
        }
    }
}

#Preview {
    LeaveRequestView()
        .environmentObject(LanguageManager.shared)
}
