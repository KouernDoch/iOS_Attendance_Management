import SwiftUI
struct Segment {
    let color: Color
    let proportion: Double
}
struct SegmentedRingGauge: View {
    @EnvironmentObject var languageManager: LanguageManager
//    @Binding var score: Int
    @Environment(\.colorScheme) var colorScheme
    
    var score: Double

    var segments: [Segment]
    var ringWidth: CGFloat = 18
    var segmentGapFraction: Double = 0.012
    var geo: GeometryProxy
    var body: some View {
        let ringSize = geo.size.width
        let centerPoint = CGPoint(x: ringSize / 2, y: geo.size.height / 2)
//            var score = Double(attendanceStatisticsViewModel.data?.payload.studentStats?.score ?? 0)
        
        let progress = max(0.0, min(1.0, score / 5.0))
        let gapHalf = segmentGapFraction * 0.5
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
        let knobChangeColor: Color = {
            if let match = startsAndEnds.first(where: { progress >= $0.start && progress <= $0.end }) {
                return match.color
            } else {
                return .green
            }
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
                        .trim(from: visibleStart.clamped(to: 0.0...0.5),
                              to: visibleEnd.clamped(to: 0.0...0.5))
                        .stroke(item.color,
                                style: StrokeStyle(lineWidth: geo.size.width * 0.06, lineCap: .round))
                        .rotationEffect(.degrees(180))
                        .frame(width: geo.size.width * 0.95)
                }
            }
            
            let knobAngleDeg = 180.0 + progress * 180.0
            let knobAngleRad = knobAngleDeg * Double.pi / 180.0
            let ringPosition = (ringSize / 1.9) - (ringWidth / 2)
            let knobX = centerPoint.x + CGFloat(cos(knobAngleRad)) * ringPosition
            let knobY = centerPoint.y + CGFloat(sin(knobAngleRad)) * ringPosition
            
            ZStack {
                Circle()
                    .fill(knobChangeColor)
                    .frame(width: ringSize * 0.12, height: ringSize * 0.12)
                    .position(x: knobX, y: knobY)
                    .shadow(color: .black.opacity(0.15), radius: 5)
                    .animation(.easeInOut(duration: 0.45), value: score)
                
                Circle()
                    .fill(.white)
                    .frame(width: ringSize * 0.015, height: ringSize * 0.015)
                    .position(x: knobX, y: knobY)
                    .animation(.easeInOut(duration: 0.45), value: score)
            }
            Text(String(format: "%.2f", score))
                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .title1).pointSize))
                .fontWeight(.bold)
                .minimumScaleFactor(0.5)
                .padding(.bottom, ringSize * 0.3)
        }
        .frame(width: geo.size.width, height: geo.size.height)    }
}

fileprivate extension Comparable {
    func clamped(to range: ClosedRange<Self>) -> Self {
        min(max(self, range.lowerBound), range.upperBound)
    }
}

struct CreditAttendanceCard: View {
    @EnvironmentObject var languageManager: LanguageManager
//    @State private var score = 3
    @Environment(\.colorScheme) var colorScheme
    
    @StateObject var studentStatisticViewModel = StudentStatisticViewModel()
    
    var geo: GeometryProxy
    var body: some View {
        VStack (alignment: .leading){

            VStack(alignment: .leading) {
                Text(languageManager.localizedString(forKey: "statistic"))
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption1).pointSize))
                    .foregroundColor(.gray)
                Text(languageManager.localizedString(forKey: "credit_attendance"))
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .footnote).pointSize))
                    .fontWeight(.semibold)
            }
            Divider()
            GeometryReader{ gaugeGeo in
                ZStack{
                    SegmentedRingGauge(
                        score: studentStatisticViewModel.studentStatistic?.payload.studentStats.score ?? 0,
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
                        Text(languageManager.localizedString(forKey: "your_attitude_score"))
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption1).pointSize))
                            .fontWeight(.semibold)
                        Text("\(languageManager.localizedString(forKey: "updated")) \(formatDateInCard(Date()))")
                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .caption1).pointSize))
                            .foregroundColor(.gray)
                    }
                    .offset(y: 35)
                }
            }

        }
        .task {
//            await attendanceStatisticsViewModel.statistics()
            await studentStatisticViewModel.fetchStudentStatistic()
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
    }
}
