//
//  OvertimeRequestView.swift
//  RDA
//
//  Created by Eang Kimlong on 10/15/25.
//

import SwiftUI
import Foundation

struct OvertimeRequestView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                Text("Overtime Request Form")
                    .font(.title2)
                    .bold()
                    .padding()
                
                Text("This is where you would create an overtime request")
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
    OvertimeRequestView()
        .environmentObject(LanguageManager.shared)
}
