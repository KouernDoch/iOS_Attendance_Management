//
//  TimePickerLabel.swift
//  RDA
//
//  Created by Eang Kimlong on 10/16/25.
//

import SwiftUI

struct TimePickerLabel: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    
    @State private var isRotated = false
    @State private var showPopup = false
    @State private var showDatePicker = false
    @State private var selectedDate = Date()
    @State private var isTicked = false
    @State private var shiftType: ShiftType = .defaultValue
    @State private var briefReason : String = ""
    let labelName : String
    @Binding var selectedCheckInTime: Date
    @Binding var isSelectedTime: Bool
    @Binding var showTimePicker : Bool
    var body: some View {
        VStack(alignment: .leading, spacing: 15){
            Text(languageManager.localizedString(forKey: labelName))
                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
            ZStack(alignment: .topTrailing) {
                HStack{
                    
                }
                HStack{
                    VStack(alignment: .leading, spacing: 2) {
                        Text(isSelectedTime ? selectedCheckInTime.formatted(date: .omitted, time: .shortened) : "--:--")
                            .foregroundStyle(.gra)
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                    }
                    Spacer()
                    Button(action:{
                        withAnimation(.easeInOut(duration: 0.3)) {
                            showTimePicker.toggle()
                        }
                    }){
                        Image(systemName: "timer")
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                            .foregroundStyle(.prime)
                    }
                    
                }
                
                .padding()
                .background(.thinMaterial)
                .cornerRadius(15)
                
            }
        }
    }
}

#Preview {
    TimePickerLabel(labelName: "Start Time", selectedCheckInTime: .constant(Date()), isSelectedTime: .constant(false), showTimePicker: .constant(false))
        .environmentObject(LanguageManager.shared)
}
