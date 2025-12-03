

import SwiftUI

struct requestPermissionCard: View {
    @EnvironmentObject var languageManager: LanguageManager
    var geo: GeometryProxy
    var profile: String
    var name: String
    var className: String
    var status: String
    var date: String
    var shiftStatus: String
    var reason: String
    var colorScheme: ColorScheme
    var categoryColor: Color
    var body: some View {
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
                .fill(categoryColor)
                .frame(width: geo.size.width * 0.015, height: geo.size.width * 0.13)
                .offset(y: geo.size.width * 0.02)
                
                AsyncImage(url: URL(string: profile)){ profile in
                    profile.resizable()
                        .clipShape(Circle())
                        .overlay {
                            Circle()
                                .stroke(.gray, lineWidth: 1)
                        }
                        .padding(.leading, geo.size.width * 0.01)
                        .offset(y: geo.size.width * 0.02)
                }placeholder: {
                    SkeletonView(shape: .circle)
                }
                .frame(width: geo.size.width * 0.12, height: geo.size.width * 0.12)
                
                VStack(alignment: .leading) {
                    Text(languageManager.localizedString(forKey: name))
                        .font(.custom(languageManager.getFont(), size: geo.size.width * 0.042))
                        .fontWeight(.semibold)
                        .foregroundColor(.blac)
                    
                    Text(languageManager.localizedString(forKey: className))
                        .font(.custom(languageManager.getFont(), size: geo.size.width * 0.034))
                        .foregroundColor(Color(red: 0.4588, green: 0.4588, blue: 0.4588))
                        .multilineTextAlignment(.leading)
                }
                .padding(.top)
                
                Spacer()
                
                Text(languageManager.localizedString(forKey: status))
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption1).pointSize))
                    .padding(.horizontal, geo.size.width * 0.03)
                    .padding(.vertical, geo.size.width * 0.022)
                    .frame(width: geo.size.width * 0.26)
                    .foregroundStyle(categoryColor)
                    .background(categoryColor.opacity(0.15))
                    .cornerRadius(7)
                    .overlay(
                        RoundedRectangle(cornerRadius: 7)
                            .stroke(categoryColor, lineWidth: 1)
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
                                Text(languageManager.localizedString(forKey: "Date"))
                                    .font(.custom(languageManager.getFont(), size: geo.size.width * 0.037))
                                    .foregroundColor(Color(red: 0.4588, green: 0.4588, blue: 0.4588))
                                
                                Text(languageManager.localizedString(forKey: date))
                                    .font(.custom(languageManager.getFont(), size: geo.size.width * 0.033))
                                    .foregroundColor(.blac)
                            }
                            .padding(.bottom, 10)
                            
                            VStack(alignment: .leading) {
                                Text(languageManager.localizedString(forKey: "Shift"))
                                    .font(.custom(languageManager.getFont(), size: geo.size.width * 0.037))
                                    .foregroundColor(Color(red: 0.4588, green: 0.4588, blue: 0.4588))
                                
                                Text(languageManager.localizedString(forKey: shiftStatus))
                                    .font(.custom(languageManager.getFont(), size:  geo.size.width * 0.033))
                                    .foregroundColor(.blac)
                            }
                        }
                        .frame(width: geo.size.width * 0.27)
//                        .offset(x: -(geo.size.width * 0.04))
                        
                        GridRow {
                            VStack(alignment: .leading) {
                                Text(languageManager.localizedString(forKey: "reason"))
                                    .font(.custom(languageManager.getFont(), size: geo.size.width * 0.037))
                                    .foregroundColor(Color(red: 0.4588, green: 0.4588, blue: 0.4588))
                                VStack{
                                    Text(languageManager.localizedString(forKey: reason))
                                        .lineLimit(4)
                                        .font(.custom(languageManager.getFont(), size: geo.size.width * 0.03))
                                        .foregroundColor(.blac)
                                }
                                .multilineTextAlignment(.leading)
                                
                                Spacer()
                            }
                            .frame(width: geo.size.width * 0.6)
//                            .offset(x: -(geo.size.width * 0.06))
                        }
                    }
                }
            }
            .padding()
        }
        .frame(width: geo.size.width * 0.92)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(UIColor.systemBackground))
                .shadow(color: Color.black.opacity(0.06), radius: 10)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                
        )
    }
}


