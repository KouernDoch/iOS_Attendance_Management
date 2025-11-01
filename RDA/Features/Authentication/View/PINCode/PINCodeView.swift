//
//  PINCodeView.swift
//  RDA
//
//  Created by sovanara  on 1/11/25.
//

import SwiftUI
import Foundation

struct PINCodeView : View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    @State var isSixDigits : Bool = false
    @State var pincode = ""
    @Binding var falbackpin : String
    @Binding var isFaceId : Bool
    @Binding var pincodeType : PincodeType
    
    var body: some View {
        VStack {
            VStack(spacing: 30){
                Image("KeyPinCode")
                    .resizable()
                    .frame(width: 70, height: 70)
                
                VStack(spacing: 10){
                    Text("set_pin")
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .largeTitle).pointSize))
                        .fontWeight(.semibold)
                        .foregroundColor(Color.prime)
                    
                    Text("please_set_up_a_pin_to_proceed")
                }
                
                PINIndecatorView(isSixDigits : $isSixDigits, pincode: $pincode, fallbackpin: $falbackpin, pincodeType: $pincodeType)
                
                Spacer()

                Button{
                    withAnimation(.smooth){
                        isSixDigits.toggle()
                    }
                } label: {
                    Text(isSixDigits ? "switch_to_6_digits" : "switch_to_4_digits")
                }
                
                NumberPaid(colorScheme: _colorScheme, pincode: $pincode, fallbackpin: $falbackpin, isFacId: $isFaceId, isSixDigitMode: $isSixDigits)
            }
        }
    }
}

#Preview {
    PINCodeView(falbackpin: .constant(""), isFaceId: .constant(false), pincodeType: .constant(.sixDigit))
        .environmentObject(LanguageManager.shared)
}
