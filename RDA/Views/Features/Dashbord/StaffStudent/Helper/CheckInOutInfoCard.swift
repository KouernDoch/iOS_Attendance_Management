import Foundation

import SwiftUI

func checkInOutInfoCard(icon: String, title: String, time: Date?, geo: GeometryProxy) -> some View {
    
    VStack(alignment: .leading) {
        HStack {
            Image(icon)
                .resizable()
                .scaledToFit()
                .padding(5)
                .frame(width: 41, height: 36)
                .background(Color(red: 0.92, green: 0.94, blue: 0.996))
                .cornerRadius(7)
            Text(title)
                .font(.system(size: geo.size.width * 0.036))
                .fontWeight(.light)
        }
        
        Text(time != nil ? formatDate(time!) : "-- : --")
            .font(.system(size: geo.size.width * 0.043))
            .fontWeight(.medium)
        Text("On Time")
            .font(.system(size: geo.size.width * 0.035))
            .fontWeight(.light)
    }
}


#Preview {
    StudentHome()
}
