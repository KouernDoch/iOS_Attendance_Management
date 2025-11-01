//
//  FallBackPINView.swift
//  RDA
//
//  Created by sovanara  on 1/11/25.
//
import SwiftUI
import Foundation

struct FallBackPINView: View {
    
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    @State var isFaceId : Bool = true
    @Binding var pincode: String
    @Binding var isSexDigits : Bool
    @State var fallbackpin : String = ""
    @Binding var pincodeType: PincodeType
    
    var body: some View {
        VStack {
            VStack(spacing: 30) {
                
                Spacer()
                
                Image(systemName: "lock.circle.dotted")
                    .padding(19)
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .title1).pointSize))
                    .foregroundColor(.yellow)
                    .overlay {
                        Circle()
                            .stroke(Color.gra.opacity(0.2), lineWidth: 1)
                    }
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: [.prime.opacity(0.5), .prime.opacity(0.2),.whi]),
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .cornerRadius(34)
                
                Text("enter_your_pin_to_swipe")
                
                
                PINIndecatorView(isSixDigits: $isSexDigits, pincode: $pincode, fallbackpin: $fallbackpin, pincodeType: $pincodeType)
                    .padding(.top)
                
                
                NumberPaid(colorScheme: _colorScheme, pincode: $pincode, fallbackpin: $fallbackpin, isFacId: $isFaceId, isSixDigitMode: $isSexDigits)
            }
        }
    }
}

#Preview {
    FallBackPINView(pincode: .constant(""), isSexDigits: .constant(false), pincodeType: .constant(.fourDigit))
        .environmentObject(LanguageManager.shared)
}
