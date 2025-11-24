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
    @State var isDateSelected: Bool = false
    @State private var initialDate: Date?
    @State private var hasAppeared: Bool = false
    var isSelectedAble: Bool = true
    var body: some View {
        VStack(alignment: .leading, spacing: 10){
            Text(languageManager.localizedString(forKey: label))
                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                .fontWeight(.medium)
            ZStack(alignment: .topTrailing) {
                HStack{
                    VStack(alignment: .leading, spacing: 2) {
                        if(colorScheme == .dark){
                            Text(isDateSelected ? selectedDate.formatted(.dateTime.month(.abbreviated).day().year()) : "--:--:--")
                                .foregroundStyle(.white)
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                                .fontWeight(.medium)
                        }else{
                            Text(isDateSelected ? selectedDate.formatted(.dateTime.month(.abbreviated).day().year()) : "--:--:--")
                                .foregroundStyle(.gra)
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                                .fontWeight(.medium)
                        }
                    }
                    Spacer()
                    Button(action:{
                        if isSelectedAble {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                showDatePicker.toggle()
                            }
                        }
                    }){
                        if(colorScheme == .dark){
                            Image(systemName: "calendar")
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                .foregroundStyle(.white)
                        }else{
                            Image(systemName: "calendar")
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                .foregroundStyle(.prime)
                        }
                    }
                    
                }
                
                .padding(.vertical, 16)
                .padding(.horizontal)
                .background(.thinMaterial)
                .cornerRadius(10)
                .onChange(of: selectedDate) { oldValue, newValue in
                    if let initial = initialDate {
                        if !Calendar.current.isDate(newValue, inSameDayAs: initial) {
                            isDateSelected = true
                        }
                    }
                }
                .onChange(of: showDatePicker) { oldValue, newValue in
                    // When date picker closes, mark as selected if a date was chosen
                    if !newValue && !isDateSelected {
                        isDateSelected = true
                    }
                }
                .onAppear {
                    if !hasAppeared {
                        initialDate = selectedDate
                        hasAppeared = true
                    }
                }
                
            }
        }
    }
}

//#Preview {
//    CalendaLabel( label: "Start Date", selectedDate: .constant(Date()), showDatePicker: .constant(false))
//        .environmentObject(LanguageManager.shared)
//}
