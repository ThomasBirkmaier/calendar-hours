import SwiftUI

/// Two lines that meet in a tip at the foot, or on the way to a cross.
///
/// Each end goes straight to its new place. So the tip opens and the lines go through one another.
struct CrossShape: Shape {
    /// From the middle to the ends of the lines on each side, in points.
    private static let chevron = 4.6
    private static let cross = 5.0

    /// How far it has turned from the tip into the cross, from 0 to 1.
    var turn: Double

    var animatableData: Double {
        get { turn }
        set { turn = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let side = Self.chevron.mixed(with: Self.cross, turn)
        let head = (-side.half).mixed(with: -side, turn)
        let (foot, inner) = (side.half.mixed(with: side, turn), 0.0.mixed(with: side, turn))
        return Path { path in
            for way in [1.0, -1] {
                path.move(to: CGPoint(x: rect.midX - way * side, y: rect.midY + head))
                path.addLine(to: CGPoint(x: rect.midX + way * inner, y: rect.midY + foot))
            }
        }
    }
}
