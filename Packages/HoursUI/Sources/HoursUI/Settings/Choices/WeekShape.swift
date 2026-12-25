import SwiftUI

/// The hours of the days from Monday to Sunday as bars that stand on one line.
///
/// A day without hours is a dot.
struct WeekShape: Shape {
    private typealias Design = ChoiceDesign.Week

    /// How wide seven days are.
    static let width =
        Double(ChoiceDesign.Week.days) * (ChoiceDesign.Week.bar + ChoiceDesign.Week.gap)
        - ChoiceDesign.Week.gap

    /// How high the bar of each day is, as a part of the height of all.
    let days: [Double]

    func path(in rect: CGRect) -> Path {
        Path { path in
            for (index, part) in days.enumerated() {
                let left = rect.minX + Double(index) * (Design.bar + Design.gap)
                if part > 0 {
                    let height = max(rect.height * part, Design.least)
                    let bar = CGRect(
                        x: left,
                        y: rect.maxY - height,
                        width: Design.bar,
                        height: height,
                    )
                    let corner = CGSize(width: Design.corner, height: Design.corner)
                    path.addRoundedRect(in: bar, cornerSize: corner, style: .circular)
                } else {
                    let dot = CGRect(
                        x: left + Design.bar.half - Design.dot,
                        y: rect.maxY - Design.dot - Design.dot,
                        width: Design.dot + Design.dot,
                        height: Design.dot + Design.dot,
                    )
                    path.addEllipse(in: dot)
                }
            }
        }
    }
}
