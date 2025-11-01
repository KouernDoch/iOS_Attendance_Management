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
                NavigationStack {
                    HeaderComponentView(userRoles: $role, geometry: geo)
                    ScrollView{
                        ZStack {
                            Color(colorScheme == .light ? Color.background : Color.clear)
                                .ignoresSafeArea(.all)
                            
                            VStack(alignment: .leading, spacing: 16){
                                HStack{
                                    Text(LanguageManager.shared.localizedString(forKey: "today_students_attendance"))
                                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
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
                                            .foregroundColor(.blac)
                                    })
                                }
                                
                                AdminMultiGaugeView()
                                    .frame(height: geo.size.width * 0.31)
                                
                                VStack (alignment: .leading){
                                    Text(languageManager.localizedString(forKey: "today_staff_attendance"))
                                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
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
                                    Text(languageManager.localizedString(forKey: "today_request_permission"))
                                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                                    VStack (spacing: 15){
                                        RequestPermissionCardView(geo: geo, role: .admin)
                                    }
                                    
                                }
                                .padding(.bottom)
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top)
                    }
                }
                .scrollIndicators(.hidden)
            }
        }
    }
    
}

#Preview {
//    HomeView(isUnlocked: .constant(true))
    ContentView()
        .environmentObject(LanguageManager.shared)
}
