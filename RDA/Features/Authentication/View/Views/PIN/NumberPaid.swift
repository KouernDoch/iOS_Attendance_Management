//
//  NumberPaid.swift
//  RDA
//
//  Created by sovanara on 1/11/25.
//

import SwiftUI
import Foundation

struct NumberPaid: View {
    
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    
    @StateObject private var pinCodeViewModel = PinCodeViewModel()
    
    private let columns: [GridItem] = [
        .init(), .init(), .init()
    ]
    
    var body: some View {
        LazyVGrid(columns: columns) {
            ForEach(1...9, id: \.self) { numberIndex in
                Button {
                    pinCodeViewModel.addValue(_value: numberIndex)
                } label: {
                    numberButton("\(numberIndex)")
                }
                .padding(7)
            }
            
            if pinCodeViewModel.isFaceId {
                Button {
                    
                } label: {
                    Image(systemName: "faceid")
                        .font(.system(size: UIFont.preferredFont(forTextStyle: .title1).pointSize))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical)
                        .foregroundColor(foregroundColor)
                }
                .padding(.top, 10)
            } else {
                Spacer()
            }
            
            Button {
                pinCodeViewModel.addValue(_value: 0)
            } label: {
                numberButton("0")
            }
            .padding(.top, 10)
            
            Button {
                pinCodeViewModel.removeValue()
            } label: {
                Image(systemName: "delete.backward")
                    .font(.system(size: UIFont.preferredFont(forTextStyle: .title1).pointSize))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical)
                    .foregroundColor(foregroundColor)
            }
            .padding(.top, 10)
        }
        .padding(.horizontal)
        .onChange(of: pinCodeViewModel.isSixDigits) { _, _ in
            pinCodeViewModel.reset()
        }
    }
        
    private func numberButton(_ text: String) -> some View {
        Text(text)
            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .title1).pointSize))
            .frame(maxWidth: .infinity)
            .fontWeight(.medium)
            .padding(25)
            .contentShape(.rect)
            .foregroundColor(foregroundColor)
            .overlay {
                Circle()
                    .fill(colorScheme == .dark ? Color.clear : Color.gray.opacity(0.06))
                    .stroke(borderColor, lineWidth: 2)
            }
    }
    
    private var foregroundColor: Color {
        colorScheme == .dark ? .white : .black
    }
    
    private var borderColor: Color {
        colorScheme == .dark ? .white : .black.opacity(0.1)
    }
}

#Preview {
    NumberPaid()
    .environmentObject(LanguageManager.shared)
}
