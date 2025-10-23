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
        VStack(alignment: .leading, spacing: 15){
            Text(languageManager.localizedString(forKey: label))
                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
            ZStack(alignment: .topTrailing) {
                HStack{
                    VStack(alignment: .leading, spacing: 2) {
                        Text(isDateSelected ? selectedDate.formatted(.dateTime.month(.abbreviated).day().year()) : "mm/dd/yyyy")
                            .foregroundStyle(.gra)
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption1).pointSize))
                    }
                    Spacer()
                    Button(action:{
                        withAnimation(.easeInOut(duration: 0.3)) {
                            showDatePicker.toggle()
                        }
                    }){
                        Image(systemName: "calendar")
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption1).pointSize))
                            .foregroundStyle(.prime)
                    }
                    
                }
                
                .padding(.vertical, 16)
                .padding(.horizontal)
                .background(.thinMaterial)
                .cornerRadius(15)
                .onChange(of: selectedDate) { oldValue, newValue in
                    if newValue != initialDate {
                        isDateSelected = true
                    }
                }
                .onAppear {
                    initialDate = Date()
                    selectedDate = Date()
                }
                
            }
        }
    }
}

#Preview {
    CalendaLabel( label: "Start Date", selectedDate: .constant(Date()), showDatePicker: .constant(false))
        .environmentObject(LanguageManager.shared)
}
