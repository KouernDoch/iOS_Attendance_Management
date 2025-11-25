//
//  CategorySelectionPopup.swift
//  RDA
//
//  Created by Eang Kimlong on 10/15/25.
//

import SwiftUI
import Foundation

struct CategorySelectionPopup: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    
    //@Binding var isPopup: Bool
    @StateObject var permissionViewModel = PermissionViewModel()
    @Binding var selectedCategory: String
    @State private var showMenu = false
    //@State private var selectMenu = ""
    var geometry : GeometryProxy
    var typeRequest: String
    var categories: [(String, String)] {
        
        if typeRequest == "Leave Request" {
            return [
                ("Special Leave", "clock.badge.exclamationmark"),
                ("Annual Leave", "clock.badge.checkmark"),
                ("Sick Leave", "person.crop.circle"),
            ]
        } else {
            return [
                ("Late", "clock.badge.exclamationmark"),
                ("Leave Early", "clock.badge.checkmark"),
                ("Go outside", "exclamationmark.triangle"),
            ]
        }
    }
    var body: some View {
        Menu {
            ForEach(categories.indices, id: \.self) { index in
                let category = categories[index]
                
                Button {
                    selectedCategory = category.0
                    permissionViewModel.category = category.0
                } label: {
                    Label(category.0, systemImage: category.1)
                }
                
                if index < categories.count - 1 {
                    Divider()
                }
            }
         } label: {
             HStack{
                 Text(selectedCategory.isEmpty ? languageManager.localizedString(forKey: "select_category") : selectedCategory.toReadableTitle())
                     .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                     .fontWeight(.medium)
                     .foregroundColor(colorScheme == .light ? Color.black.opacity(0.56) : Color.white.opacity(0.56))
                     .lineLimit(1)
                 Spacer()
                 Image(systemName: "chevron.down")
                     .resizable()
                     .scaledToFit()
                     .frame(width: geometry.size.width*0.04)
                     .foregroundColor(colorScheme == .light ? Color.black.opacity(0.56) : Color.white.opacity(0.56))
             }
         }
         .padding()
         .frame(maxWidth: .infinity)
         .background(Color.gray.opacity(0.05))
         .cornerRadius(15)
    }
}

#Preview {
    GeometryReader{ geo in
        CategorySelectionPopup(selectedCategory: .constant("") , geometry: geo, typeRequest: "Permission")
    }
//    CategorySelectionPopup(
//        isPopup: .constant(true),
//        selectedCategory: .constant("Late Check-In")
//    )
    .environmentObject(LanguageManager.shared)
}
