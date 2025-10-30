//
//  DateSelect.swift
//  RDA
//
//  Created by sovanara on 12/10/25.
//

import SwiftUI

struct DateSelect: View {
    @EnvironmentObject var languageManager: LanguageManager
    @State private var selectedMonth = Calendar.current.component(.month, from: Date())
    private let months = Array(1...12)
    
    let onMonthSelected: (Int) -> Void
    
    private var monthNames: [String] {
        let formatter = DateFormatter()
        formatter.locale = languageManager.currentLocale
        return formatter.shortMonthSymbols
    }
    
    var body: some View {
        GeometryReader { geometry in
            let rows = [GridItem(.fixed(geometry.size.height))]
            ScrollViewReader { scrollProxy in
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHGrid(rows: rows, spacing: geometry.size.width * 0.065) {
                        ForEach(months, id: \.self) { month in
                            MonthCard(
                                monthNumber: month,
                                monthName: monthNames[month - 1],
                                isSelected: month == selectedMonth,
                                cardWidth: geometry.size.width * 0.1,
                                cardHeight: geometry.size.height * 1,
                                geometry: geometry
                            ) {
                                withAnimation {
                                    selectedMonth = month
                                    scrollProxy.scrollTo(month, anchor: .center)
                                }
                                onMonthSelected(month)
                            }
                            .id(month)
                        }
                    }
                    .padding(.horizontal, geometry.size.width * 0.05)
                    .padding(.vertical, 10)
                }
                .onAppear {
                    onMonthSelected(selectedMonth)
                    withAnimation(.easeInOut(duration: 0.4)) {
                        scrollProxy.scrollTo(selectedMonth, anchor: .center)
                    }
                }
            }
        }
        .frame(height: 60)
    }
}

struct MonthCard: View {
    let monthNumber: Int
    let monthName: String
    let isSelected: Bool
    let cardWidth: CGFloat
    let cardHeight: CGFloat
    let geometry: GeometryProxy
    let onTap: () -> Void
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: cardHeight * 0.05) {
                Text(String(format: "%02d", monthNumber))
                    .font(.system(size: cardWidth * 0.35, weight: .bold))
                    .foregroundColor(isSelected ? .white : (colorScheme == .dark ? .white : .black))
                
                Text(monthName)
                    .font(.system(size: cardWidth * 0.25, weight: .semibold))
                    .foregroundColor(isSelected ? .white : (colorScheme == .dark ? .white.opacity(0.9) : .black))
            }
            .frame(width: cardWidth, height: cardHeight)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: cardWidth * 0.2)
                        .fill(.ultraThinMaterial)
                    
                    if colorScheme == .dark {
                        RoundedRectangle(cornerRadius: cardWidth * 0.2)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color.cyan.opacity(isSelected ? 0.5 : 0.25),
                                        Color.prime.opacity(isSelected ? 0.8 : 0.2),
                                        Color.cyan.opacity(0.1)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .opacity(isSelected ? 1 : 0.5)
                            .animation(.easeInOut(duration: 0.3), value: isSelected)
                    } else {
                        RoundedRectangle(cornerRadius: cardWidth * 0.2, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color.white,
                                        Color.gray.opacity(0.05)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    }
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: cardWidth * 0.2, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(colorScheme == .dark ? 0.5 : 0.3),
                                Color.clear
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: isSelected ? 1.2 : 0.8
                    )
            )
            .shadow(
                color: (colorScheme == .dark
                        ? (isSelected ? Color.blue.opacity(0.2) : Color.cyan.opacity(0.1))
                        : Color.black.opacity(0.1)),
                radius: isSelected ? 18 : 10,
                x: 0,
                y: isSelected ? 7 : 6
            )
            .animation(.easeInOut(duration: 0.3), value: isSelected)
        }
        .buttonStyle(PlainButtonStyle())
    }
}


#Preview {
    VStack(spacing: 20) {
        DateSelect { selectedMonth in
            print("Selected month: \(selectedMonth)")
        }
    }
    .environmentObject(LanguageManager.shared)
}
