

import SwiftUI

struct RequestPermissionCardView: View {
    
    var geo: GeometryProxy
    
    var body: some View {
        VStack{
            HStack{
                
//                    Rectangle()
                UnevenRoundedRectangle(cornerRadii: .init(
                            topLeading: 0,       // No radius on top-left
                            bottomLeading: 0,    // No radius on bottom-left
                            bottomTrailing: 15,  // Radius on bottom-right
                            topTrailing: 15      // Radius on top-right
                        ), style: .continuous)
                .fill(.red)
                .frame(width: geo.size.width * 0.015, height: geo.size.width * 0.13)
                .offset(y: 9)
                
                Image("student4")
                    .resizable()
                    .frame(width: geo.size.width * 0.12, height: geo.size.width * 0.12)
                    .clipShape(Circle())
                    .padding(.leading, 5)
                    .padding(.top)
                
                VStack (alignment: .leading){
                    Text("Kanha Manuth")
                        .font(.system(size: geo.size.width * 0.045))
                        .fontWeight(.semibold)
                        .padding(.bottom, geo.size.width * 0.001)
                    Text("Class PVH")
                        .font(.system(size: geo.size.width * 0.034))
                        .foregroundColor(Color(red: 0.4588, green: 0.4588, blue: 0.4588))

                }
                .padding(.top)
                
                Spacer()
                
                Text("Late")
                    .padding(.horizontal, geo.size.width * 0.07)
                    .padding(.vertical, geo.size.width * 0.022)
                    .font(.system(size: geo.size.width * 0.032))
                    .foregroundStyle(.red)
                    .background(Color.red.opacity(0.15))
                    .cornerRadius(7)
                    .overlay(content: {
                        RoundedRectangle(cornerRadius: 7)
                            .stroke(Color.red, lineWidth: 1)
                    })
                    .padding()
            }
            
            Rectangle()
                .fill(.gray.opacity(0.15))
                .frame(height: 3)
                .padding(.horizontal)
                .offset(y: 5)
            
            VStack{
                
                Grid{
                    GridRow {
                        Grid (alignment: .leadingFirstTextBaseline){
                            VStack(alignment: .leading){
                                Text("Date")
                                    .font(.system(size: geo.size.width * 0.037))
                                    .foregroundColor(Color(red: 0.4588, green: 0.4588, blue: 0.4588))
                                Text("27-08-2029")
                                    .font(.system(size: geo.size.width * 0.033))
                            }
                            .padding(.bottom, 10)
                            
                            VStack(alignment: .leading){
                                Text("Shift")
                                    .font(.system(size: geo.size.width * 0.037))
                                    .foregroundColor(Color(red: 0.4588, green: 0.4588, blue: 0.4588))
                                Text("Morning")
                                    .font(.system(size: geo.size.width * 0.033))

                            }

                        }
                        .frame(width: geo.size.width * 0.27)
                        .offset(x: -14)
                        
                        GridRow{
                            VStack(alignment: .leading){
                                Text("Reason")
                                    .font(.system(size: geo.size.width * 0.037))
                                    .foregroundColor(Color(red: 0.4588, green: 0.4588, blue: 0.4588))

                                Text("Dear teacher, My name is San Simaneth. I would like to ask permission for being late today. Thanks teacher")
                                    .font(.system(size: geo.size.width * 0.03))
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
        )    }
}

#Preview {
    ContentView()
        .environmentObject(LanguageManager.shared)
}
