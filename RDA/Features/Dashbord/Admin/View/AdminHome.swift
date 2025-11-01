import SwiftUI
import Foundation

struct HomeView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @State var role: UserRoles = .admin
    @Binding var isUnlocked: Bool
    
    @State var isSelected: Bool = false
    
    let filterOptions: [String] = ["PVH", "KPS", "BTB", "PP", "SR"]
    @State var selectedFilters: Set<String> = []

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
                                        Text("today_students_attendance")
                                            .font(.system(size: geo.size.width * 0.045))
                                            .padding(.vertical, geo.size.width * 0.03)
                                        
                                        Spacer()
                                        
                                        Menu(content: {
                                            ForEach(filterOptions, id: \.self) { item in
                                                Button(action: {
                                                    if selectedFilters.contains(item) {
                                                        selectedFilters.remove(item)
                                                    } else {
                                                        selectedFilters.insert(item)
                                                    }
                                                }, label: {
                                                    Image(systemName: selectedFilters.contains(item) ? "checkmark.square.fill" : "square")
                                                    Text(item)
                                                })
                                            }
                                        }, label: {
                                            Image(systemName: "slider.horizontal.3")
                                                .resizable()
                                                .scaledToFit()
                                                .frame(width: geo.size.width * 0.05)
                                                .foregroundColor(.black)
                                        })
                                    }

                                    AdminMultiGaugeView()
                                        .frame(height: geo.size.width * 0.31)
                                    
                                    VStack (alignment: .leading){
                                        Text("today_staff_attendance")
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
                                        Text("today_request_permission")
                                            .font(.system(size: geo.size.width * 0.045))
                                            .padding(.vertical, geo.size.width * 0.03)
                                        
                                        VStack (spacing: 15){
                                            RequestPermissionCardView(geo: geo, role: .admin)
                                            
                                        }
                                        
                                    }
                                    
                                    
                                }
                                
                            }
                            .padding(.horizontal)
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
