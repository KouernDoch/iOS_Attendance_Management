

import SwiftUI
import Foundation

struct SegmentedRingGaugeStaff: View {
    @Binding var totalAttendance: Double
    @Environment(\.colorScheme) var colorScheme
    
    var segments: [Segment]
    var ringWidth: CGFloat = 18
    var segmentGapFraction: Double = 0.012
    
    var geo: GeometryProxy
    
    var body: some View {
            
            // MARK: - Core Measurements
        let ringSize = geo.size.width
            let gapHalf = segmentGapFraction * 0.5
            
            // MARK: - Calculate Segment Start and End
            let total = segments.reduce(0) { $0 + $1.proportion }
            let startsAndEnds: [(start: Double, end: Double, color: Color)] = {
                var result: [(Double, Double, Color)] = []
                var cumulative = 0.0
                for seg in segments {
                    let segNorm = seg.proportion / total
                    result.append((cumulative, cumulative + segNorm, seg.color))
                    cumulative += segNorm
                }
                return result
            }()
                        
            ZStack {
                ForEach(Array(startsAndEnds.enumerated()), id: \.offset) { _, item in
                    let startHalf = item.start * 0.5
                    let endHalf = item.end * 0.5
                    let segLenHalf = endHalf - startHalf
                    
                    let visibleStart = startHalf + gapHalf / 2
                    let visibleLen = max(0.0, segLenHalf - gapHalf)
                    let visibleEnd = visibleStart + visibleLen
                    
                    if visibleLen > 0 {
                        Circle()
                            .trim(from: visibleStart, to: visibleEnd)
                            .stroke(item.color,
                                    style: StrokeStyle(lineWidth: geo.size.width * 0.06, lineCap: .round))
                            .rotationEffect(.degrees(180))
                            .frame(width: geo.size.width * 0.95)
                    }
                }

                Text("\(totalAttendance, specifier: "%.0f")")
                    .font(.system(size: ringSize * 0.2, weight: .bold, design: .rounded))
                    .minimumScaleFactor(0.5)
                    .padding(.bottom, ringSize * 0.3)

            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
}

struct TotalAttendanceCard: View {
    
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    
    //    let presentCount: Double
    //    let lateCount: Double
    //    var totalAttendance: Double{
    //        presentCount + lateCount
    //    }
    
    @StateObject var staffStatisticViewModel = StaffStatisticViewModel()
    
    
    var geo: GeometryProxy
    var body: some View {
        VStack (alignment: .leading){
            
            let totalAttendance = Double(staffStatisticViewModel.staffStatisticModelStaffStats?.totalAttendance ?? 0)
            
            VStack(alignment: .leading) {
                Text(languageManager.localizedString(forKey: "statistic"))
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption1).pointSize))
                    .foregroundColor(.gray)
                Text(languageManager.localizedString(forKey: "total_attendance"))
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                    .fontWeight(.semibold)
            }
            
            Divider()
            
            GeometryReader{ gaugeGeo in
                ZStack{
                    
                    SegmentedRingGaugeStaff(
                        totalAttendance: .constant(totalAttendance), // binding constant
                        segments: [
                            Segment(color: Color(red: 0.95, green: 0.4, blue: 0.5), proportion: 0.33),
                            Segment(color: Color(red: 0.99, green: 0.6, blue: 0.7), proportion: 0.16),
                            Segment(color: Color(red: 0.98, green: 0.85, blue: 0.32), proportion: 0.17),
                            Segment(color: Color(red: 0.45, green: 0.96, blue: 0.6), proportion: 0.15)
                        ],
                        ringWidth: 15,
                        segmentGapFraction: 0.055,
                        geo: gaugeGeo
                    )
                    .frame(width: geo.size.width * 0.33)
                    
                    
                    VStack(spacing: 4) {
                        Text(languageManager.localizedString(forKey: "your_attendance"))
                            .font(.system(size: geo.size.width * 0.035))
                            .fontWeight(.semibold)
                        
                        Text("\(languageManager.localizedString(forKey: "updated")) \(formatDateInCard(Date()))")
                            .font(.system(size: geo.size.width * 0.028))
                            .foregroundColor(.gray)
                    }
                    .offset(y: 35)
                }
                
            }
            
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.whi)
                .fill(colorScheme == .dark ? .black : .white)
                .shadow(color: Color.black.opacity(0.06), radius: 10, x: 0, y: 6)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
        )
        .task {
            await staffStatisticViewModel.fetchStaffStatistic()
        }
    }
}
