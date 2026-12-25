import SwiftUI

/// Two short upright lines above and below a bar, at a target or a goal.
struct Notches: Shape {
    /// The space between a bar and a notch.
    private static let gap = 2.0

    /// Where they stand, as a part of the width.
    var place: Double
    /// How long each of them is, in points.
    let length: Double
    /// How thick the bar between them is.
    let bar: Double
    /// The pixels of the screen.
    let grid: PixelGrid

    var animatableData: Double {
        get { place }
        set { place = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let start = bar.half + Self.gap
        let line = { (top: Double, foot: Double) in
            grid.upright(
                rect.minX + rect.width * place,
                from: top,
                to: foot,
                width: LineWidth.target,
            )
        }
        return Path { path in
            path.addRect(line(rect.midY - start - length, rect.midY - start))
            path.addRect(line(rect.midY + start, rect.midY + start + length))
        }
    }
}
