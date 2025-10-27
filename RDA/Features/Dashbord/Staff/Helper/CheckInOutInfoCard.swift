import Foundation

import SwiftUI

func checkInOutInfoCard(icon: String, title: String, time: Date?, geo: GeometryProxy, colorScheme: ColorScheme) -> some View {
        
    VStack(alignment: .leading) {
        HStack {
            Image(icon)
                .resizable()
                .scaledToFit()
                .frame(width: geo.size.width * 0.06)
                .padding(.vertical, geo.size.width * 0.02)
                .padding(.horizontal, geo.size.width * 0.032)
                .background(Color(red: 0.92, green: 0.94, blue: 0.996))
                .cornerRadius(7)
            Text(title)
                .font(.system(size: geo.size.width * 0.036))
                .fontWeight(.light)
//                .foregroundStyle(colorScheme == .dark ? .black : .black)
        }
        
        Text(time != nil ? formatDateTime(time!) : "-- : --")
            .font(.system(size: geo.size.width * 0.043))
            .fontWeight(.medium)
//            .foregroundStyle(colorScheme == .dark ? .black : .black)

        Text("On Time")
            .font(.system(size: geo.size.width * 0.035))
            .fontWeight(.light)
//            .foregroundStyle(colorScheme == .dark ? .black : .black)
    }
}


#Preview {
    StudentHome()
        .environmentObject(LanguageManager.shared)
}
