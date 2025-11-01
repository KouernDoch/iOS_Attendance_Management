//
//  PINIndecatorView.swift
//  RDA
//
//  Created by sovanara  on 1/11/25.
//
import SwiftUI
import Foundation

struct PINIndecatorView : View {
    
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    
    @Binding var isSixDigits : Bool
    @Binding var pincode : String
    @Binding var fallbackpin : String
    @Binding var pincodeType : PincodeType
    
    var body: some View {
        HStack(spacing: 20){
            
            if isSixDigits {
                ForEach(0..<4){ index in
                    Circle()
                        .fill(pincode.count > index || fallbackpin.count > index ? Color.prime : Color.clear)
                        .frame(width: 20, height: 20)
                        .overlay {
                            Circle()
                                .stroke(colorScheme == .dark ? Color.white : Color.prime.opacity(0.5), lineWidth: 1)
                        }
                }
            } else {
                ForEach(0..<6){ index in
                    Circle()
                        .fill(pincode.count > index || fallbackpin.count > index ? Color.prime : Color.clear)
                        .frame(width: 20, height: 20)
                        .overlay {
                            Circle()
                                .stroke(colorScheme == .dark ? Color.white : Color.prime.opacity(0.5), lineWidth: 1)
                        }
                }
            }
        }
    }
}

#Preview {
    PINIndecatorView(isSixDigits: .constant(false), pincode: .constant(""), fallbackpin: .constant(""), pincodeType: .constant(.sixDigit))
        .environmentObject(LanguageManager.shared)
}
