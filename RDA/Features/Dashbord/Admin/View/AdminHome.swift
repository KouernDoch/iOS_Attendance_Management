import SwiftUI
import Foundation

struct HomeView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @State var role: UserRoles = .admin
    @Binding var isUnlocked: Bool
    
    var body: some View {
        GeometryReader{ geo in
            VStack{
                HeaderComponentView(userRoles: $role, geometry: geo)
                ScrollView{
                    NavigationStack {
                        ZStack {
                            Color(colorScheme == .light ? Color.background : Color.clear)
                                .ignoresSafeArea(.all)
                            
                            VStack(spacing: 16) {
                                
                                VStack(alignment: .leading){
                                    HStack{
                                        Text("Today Student's Attendance")
                                            .font(.system(size: geo.size.width * 0.045))
                                            .padding(.vertical, geo.size.width * 0.03)
                                        
                                        Spacer()
                                        
                                        Image(systemName: "slider.horizontal.3")
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: geo.size.width * 0.05)
                                            .foregroundColor(.blac)
                                        
                                    }
                                    AdminMultiGaugeView()
                                        .frame(height: geo.size.width * 0.31)
                                    
                                    VStack (alignment: .leading){
                                        Text("Today Staff's Attendance")
                                            .font(.system(size: geo.size.width * 0.045))
                                            .padding(.vertical, geo.size.width * 0.03)
                                        
                                        Grid (alignment: .topLeading, horizontalSpacing: 16){
                                            GridRow{
                                                StaffAttendanceView(geo: geo)
                                                    .overlay(
                                                        RoundedRectangle(cornerRadius: 10)
                                                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                                    )
                                                
                                                Grid (alignment: .topLeading, verticalSpacing: 16){
                                                    GridRow{
                                                        StaffLateView(geo: geo)
                                                            .overlay(
                                                                RoundedRectangle(cornerRadius: 10)
                                                                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                                            )
                                                    }
                                                    
                                                    GridRow{
                                                        StaffAbsentView(geo: geo)
                                                            .overlay(
                                                                RoundedRectangle(cornerRadius: 10)
                                                                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                                            )
                                                    }
                                                }
                                            }
                                        }
                                    }
                                    
                                    VStack (alignment: .leading){
                                        Text("Today Request Permission")
                                            .font(.system(size: geo.size.width * 0.045))
                                            .padding(.vertical, geo.size.width * 0.03)
                                        
                                        VStack (spacing: 15){
                                            RequestPermissionCardView(geo: geo)
                                            
                                        }
                                        
                                    }
                                    
                                    
                                }
                                
                            }
                            .padding(.horizontal)
                            .padding(.bottom)
                        }
                    }
                }
            }
        }
    }
}

#Preview {
//    HomeView(isUnlocked: .constant(true))
    ContentView()
        .environmentObject(LanguageManager.shared)
}
