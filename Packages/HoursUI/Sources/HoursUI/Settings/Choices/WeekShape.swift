import SwiftUI

/// The hours of the days from Monday to Sunday as bars that stand on one line.
///
/// A day without hours is a dot. All of it is as large as its width asks for.
struct WeekShape: Shape {
    private typealias Design = ChoiceDesign.Week

    /// How wide seven days are.
    static let width =
        Double(ChoiceDesign.Week.days) * (ChoiceDesign.Week.bar + ChoiceDesign.Week.gap)
        - ChoiceDesign.Week.gap

    /// How high the bar of each day is, as a part of the height of all.
    let days: [Double]

    func path(in rect: CGRect) -> Path {
        let scale = rect.width / Self.width
        return Path { path in
            for (index, part) in days.enumerated() {
                let left = rect.minX + Double(index) * (Design.bar + Design.gap) * scale
                if part > 0 {
                    let height = max(rect.height * part, Design.least * scale)
                    let bar = CGRect(
                        x: left,
                        y: rect.maxY - height,
                        width: Design.bar * scale,
                        height: height,
                    )
                    let corner = CGSize(
                        width: Design.corner * scale,
                        height: Design.corner * scale,
                    )
                    path.addRoundedRect(in: bar, cornerSize: corner, style: .circular)
                } else {
                    let dot = Design.dot * scale
                    let place = CGRect(
                        x: left + Design.bar.half * scale - dot,
                        y: rect.maxY - dot - dot,
                        width: dot + dot,
                        height: dot + dot,
                    )
                    path.addEllipse(in: place)
                }
            }
        }
    }
}
