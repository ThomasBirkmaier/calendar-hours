import SwiftUI

/// The line behind the columns that is as high as the target hours of each week, in soft curves
/// from one height to the next one.
struct TargetLine: Shape {
    /// A level piece of the line.
    struct Piece: Equatable {
        /// Where it begins and where it ends.
        let left: Double
        let right: Double
        /// How high it lies.
        let level: Double
    }

    /// The target of each week as a part of the highest column, from the left to the right, or nil
    /// without one.
    let targets: [Double?]
    /// Where things stand.
    let measures: WidgetMeasures

    /// The level pieces, one for each week with a target.
    ///
    /// The first and the last week reach to the margins.
    var pieces: [Piece] {
        let half = WeeksDesign.pitch(in: measures).half
        let width = measures.grid.width(LineWidth.fine)
        return targets.enumerated()
            .compactMap { index, target in
                guard let target else { return nil }
                let middle = WeeksDesign.middle(of: index, in: measures)
                let top = measures.grid.edge(around: WeeksDesign.top(of: target), width: width)
                return Piece(
                    left: index == 0 ? measures.left : middle - half,
                    right: index == targets.count - 1 ? measures.right : middle + half,
                    level: top + width.half,
                )
            }
    }

    func path(in _: CGRect) -> Path {
        let reach = WeeksDesign.pitch(in: measures) * WeeksDesign.Target.reach
        let levels = pieces
        var path = Path()
        guard let first = levels.first, let last = levels.last else { return path }
        path.move(to: CGPoint(x: first.left, y: first.level))
        for (piece, next) in zip(levels, levels.dropFirst()) {
            let end = CGPoint(x: next.left + reach, y: next.level)
            path.addLine(to: CGPoint(x: piece.right - reach, y: piece.level))
            path.addCurve(
                to: end,
                control1: CGPoint(x: next.left, y: piece.level),
                control2: CGPoint(x: piece.right, y: next.level),
            )
        }
        path.addLine(to: CGPoint(x: last.right, y: last.level))
        return path
    }
}
