//
//  TickLabelView.swift
//  RDA
//
//  Created by Eang Kimlong on 10/15/25.
//

import SwiftUI

struct TickLabelView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    
    
    @State private var isTicked: Bool = false
    @Binding var shiftType: ShiftType
    let label: ShiftType
    var body: some View {
        HStack(spacing: 15){
            Button(action:{
                //isTicked.toggle()
                shiftType = label
            }){
                RoundedRectangle(cornerRadius: 5)
                    .fill(Color.clear)
                    .stroke(Color.gra, style:StrokeStyle(lineWidth: 1.5))
                    .frame(width: 25, height: 25)
                    .overlay(alignment: .center){
                        if (shiftType == label){
                            Image(systemName: "checkmark")
                                .foregroundStyle(.secon)
                        }
                    }
            }
            
            Text(languageManager.localizedString(forKey: label.rawValue.toReadableTitle().capitalized))
                .foregroundStyle(.gra)
                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
        }
    }
}

#Preview {
    //TickLabelView()
}
