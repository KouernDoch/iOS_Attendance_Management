

import SwiftUI

func requestPermissionCard(
    geo: GeometryProxy,
    profile: String,
    name: String,
    className: String,
    status: String,
    date: String,
    shiftStatus: String,
    reason: String,
    colorScheme: ColorScheme
) -> some View {
    VStack {
        HStack {
            UnevenRoundedRectangle(
                cornerRadii: .init(
                    topLeading: 0,
                    bottomLeading: 0,
                    bottomTrailing: 15,
                    topTrailing: 15
                ),
                style: .continuous
            )
            .fill(.red)
            .frame(width: geo.size.width * 0.015, height: geo.size.width * 0.13)
            .offset(y: 9)
            
            Image(profile)
                .resizable()
                .frame(width: geo.size.width * 0.12, height: geo.size.width * 0.12)
                .clipShape(Circle())
                .padding(.leading, 5)
                .padding(.top)
            
            VStack(alignment: .leading) {
                Text(name)
                    .font(.system(size: geo.size.width * 0.045))
                    .fontWeight(.semibold)
                    .foregroundColor(.black)
                
                Text(className)
                    .font(.system(size: geo.size.width * 0.034))
                    .foregroundColor(Color(red: 0.4588, green: 0.4588, blue: 0.4588))
            }
            .padding(.top)
            
            Spacer()
            
            Text(status)
                .padding(.horizontal, geo.size.width * 0.07)
                .padding(.vertical, geo.size.width * 0.022)
                .font(.system(size: geo.size.width * 0.032))
                .foregroundStyle(.red)
                .background(Color.red.opacity(0.15))
                .cornerRadius(7)
                .overlay(
                    RoundedRectangle(cornerRadius: 7)
                        .stroke(Color.red, lineWidth: 1)
                )
                .padding()
        }
        
        Rectangle()
            .fill(.gray.opacity(0.15))
            .frame(height: 3)
            .padding(.horizontal)
            .offset(y: 5)
        
        VStack {
            Grid {
                GridRow {
                    Grid(alignment: .leadingFirstTextBaseline) {
                        VStack(alignment: .leading) {
                            Text("Date")
                                .font(.system(size: geo.size.width * 0.037))
                                .foregroundColor(Color(red: 0.4588, green: 0.4588, blue: 0.4588))
                            
                            Text(date)
                                .font(.system(size: geo.size.width * 0.033))
                                .foregroundColor(.black)
                        }
                        .padding(.bottom, 10)
                        
                        VStack(alignment: .leading) {
                            Text("Shift")
                                .font(.system(size: geo.size.width * 0.037))
                                .foregroundColor(Color(red: 0.4588, green: 0.4588, blue: 0.4588))
                            
                            Text(shiftStatus)
                                .font(.system(size: geo.size.width * 0.033))
                                .foregroundColor(.black)
                        }
                    }
                    .frame(width: geo.size.width * 0.27)
                    .offset(x: -14)
                    
                    GridRow {
                        VStack(alignment: .leading) {
                            Text("Reason")
                                .font(.system(size: geo.size.width * 0.037))
                                .foregroundColor(Color(red: 0.4588, green: 0.4588, blue: 0.4588))
                            
                            Text(reason)
                                .font(.system(size: geo.size.width * 0.03))
                                .foregroundColor(.black)
                        }
                    }
                }
            }
        }
        .padding()
    }
    .background(
        RoundedRectangle(cornerRadius: 12)
            .fill(Color.white)
            .shadow(color: Color.black.opacity(0.06), radius: 10)
    )
}


#Preview {
    ContentView()
        .environmentObject(LanguageManager.shared)
}
