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
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: cardHeight * 0.05) {
                Text(String(format: "%02d", monthNumber))
                    .font(.system(size: cardWidth * 0.35))
                    .foregroundColor(isSelected ? Color.white : Color.black)
                Text(monthName)
                    .font(.system(size: cardWidth * 0.25))
                    .foregroundColor(isSelected ? .white : .black)
            }
            .frame(width: cardWidth, height: cardHeight)
            .background(
                RoundedRectangle(cornerRadius: cardWidth * 0.2)
                    .fill(isSelected ? Color.blue : Color.white)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cardWidth * 0.2)
                    .stroke(isSelected ? Color.blue : Color.gray.opacity(0.4), lineWidth: isSelected ? 1 : 0.5)
            )
            .shadow(
                color: .black.opacity(0.09),
                radius: geometry.size.width * 0.01,
                x: 0,
                y: geometry.size.width * 0.01
            )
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
