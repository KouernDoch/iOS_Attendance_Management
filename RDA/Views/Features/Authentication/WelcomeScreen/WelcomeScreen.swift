
import SwiftUI

struct WelcomeScreen: View {
    var body: some View {
        GeometryReader { geo in
            VStack{
//                Spacer()

                Image("welcome")
                    .resizable()
                    .scaledToFit()
                    .frame(width: geo.size.width * 0.9)
                    .padding(.top, geo.size.width * 0.15)
                
                Spacer()
                
                VStack{
                    Text("Make every minute\ncount.")
                        .font(.system(size: geo.size.width * 0.09, weight: .bold))
                        .multilineTextAlignment(.center)
                        .foregroundColor(Color(red: 30/255, green: 136/255, blue: 229/255))
                        .padding(.bottom, geo.size.width * 0.03)
                    
                    Text("Monitor your attendance and stay consistent with your learning goals.")
                        .font(.system(size: geo.size.width * 0.04))
                        .multilineTextAlignment(.center)
                        .foregroundColor(.black.opacity(0.7))
                        .padding(.horizontal, geo.size.width * 0.09)
                }
                .padding(.bottom, geo.size.width * 0.15)
                
                Spacer()
                
                HStack{
                    Spacer()
                    Button(action: {
                        print("Login tapped")
                    }) {
                        Text("Login")
                            .font(.system(size: geo.size.width * 0.05, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: geo.size.width * 0.3)
                            .padding()
                            .background(Color(red: 30/255, green: 136/255, blue: 229/255))
                            .cornerRadius(geo.size.width * 0.03)
                            .shadow(color: Color.blue.opacity(0.3), radius: 8, x: 0, y: 5)
                    }
                    .padding(.horizontal, geo.size.width * 0.09)
                    .padding(.bottom, geo.size.width * 0.15)
                }
            }
            .frame(width: geo.size.width)
            .ignoresSafeArea(edges: .top)
            .background(
                ZStack {
                    LinearGradient(
                        gradient: Gradient(colors: [Color.white, Color.white.opacity(0.95)]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    
                    Circle()
                        .fill(Color.blue.opacity(0.015))
                        .frame(width: geo.size.width * 1.15)
                        .offset(x: geo.size.width * 0.18, y: -(geo.size.width * 0.8))
                        .overlay(content: {
                            RoundedRectangle(cornerRadius: 500)
                                .stroke(Color.blue.opacity(0.05), lineWidth: 2)
                                .offset(x: geo.size.width * 0.18, y: -(geo.size.width * 0.8))
                        })
                    
                    Rectangle()
                        .stroke(Color.blue.opacity(0.05), lineWidth: 2)
                        .frame(width: geo.size.width * 0.8, height: geo.size.width * 0.8)
                        .rotationEffect(.degrees(30))
                        .offset(x: -250, y: 360)
                    
                    Rectangle()
                        .stroke(Color.blue.opacity(0.05), lineWidth: 2)
                        .frame(width: geo.size.width * 0.8, height: geo.size.width * 0.8)
                        .rotationEffect(.degrees(0))
                        .offset(x: -250, y: 360)
                }
                    .ignoresSafeArea()
            )
        }
    }
}

#Preview {
    WelcomeScreen()
}
