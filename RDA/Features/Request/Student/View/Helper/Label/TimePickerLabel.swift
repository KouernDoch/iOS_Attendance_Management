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
                    VStack(alignment: .leading, spacing: 2) {
                        Text(isSelectedTime ? selectedCheckInTime.formatted(date: .omitted, time: .shortened) : "--:--")
                            .foregroundStyle(colorScheme == .dark ? Color.white.opacity(0.8) : Color.gra)
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .callout).pointSize))
                    }
                    Spacer()
                    Button(action:{
                        withAnimation(.easeInOut(duration: 0.3)) {
                            showTimePicker.toggle()
                        }
                    }){
                        Image(colorScheme == .dark ? "clockTimeLight" : "clockTimeDark")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 20, height: 20)
                    }
                    
                }
                
                .padding()
                .background(.thinMaterial)
                .cornerRadius(15)
                .overlay {
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.gray.opacity(0.3), style: StrokeStyle(lineWidth: 1))
                }
            }
        }
    }
}

#Preview {
    TimePickerLabel(labelName: "Start Time", selectedCheckInTime: .constant(Date()), isSelectedTime: .constant(false), showTimePicker: .constant(false))
        .environmentObject(LanguageManager.shared)
}
