import SwiftUI

/// The tick of a choice, drawn from its short to its long end.
struct TickShape: Shape {
    /// The three ends of the lines, as parts of the square.
    private static let (startLeft, startTop) = (0.16, 0.55)
    private static let (footLeft, footTop) = (0.39, 0.77)
    private static let (endLeft, endTop) = (0.84, 0.3)

    func path(in rect: CGRect) -> Path {
        let point = { (left: Double, top: Double) in
            CGPoint(x: rect.minX + rect.width * left, y: rect.minY + rect.height * top)
        }
        return Path { path in
            path.move(to: point(Self.startLeft, Self.startTop))
            path.addLine(to: point(Self.footLeft, Self.footTop))
            path.addLine(to: point(Self.endLeft, Self.endTop))
        }
    }
}
