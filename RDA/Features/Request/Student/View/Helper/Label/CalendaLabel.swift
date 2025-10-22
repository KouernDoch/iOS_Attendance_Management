//
//  CalendaLabel.swift
//  RDA
//
//  Created by Eang Kimlong on 10/16/25.
//

import SwiftUI

struct CalendaLabel: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) private var dismiss
    let label: String
    @Binding var selectedDate: Date
    @Binding var showDatePicker: Bool
    @State private var isDateSelected: Bool = false
    @State private var initialDate: Date = Date()
    var body: some View {
        VStack(alignment: .leading){
            Text(languageManager.localizedString(forKey: label))
            ZStack(alignment: .topTrailing) {
                HStack{
                    VStack(alignment: .leading, spacing: 2) {
                        Text(isDateSelected ? selectedDate.formatted(.dateTime.month(.abbreviated).day().year()) : "mm/dd/yyyy")
                            .foregroundStyle(.gra)
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                    }
                    Spacer()
                    Button(action:{
                        withAnimation(.easeInOut(duration: 0.3)) {
                            showDatePicker.toggle()
                        }
                    }){
                        Image(systemName: "calendar")
                            .foregroundStyle(.prime)
                    }
                    
                }
                
                .padding()
                .background(.thinMaterial)
                .cornerRadius(11)
                .onChange(of: selectedDate) { oldValue, newValue in
                    // Check if the date has actually changed from the initial date
                    if newValue != initialDate {
                        isDateSelected = true
                    }
                }
                .onAppear {
                    // Set initial date to current date
                    initialDate = Date()
                    selectedDate = Date()
                }
                
            }
        }
    }
}
