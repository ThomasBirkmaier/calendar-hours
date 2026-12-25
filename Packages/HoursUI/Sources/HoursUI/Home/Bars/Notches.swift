import SwiftUI

/// Two short upright lines above and below a bar, at a target or a goal.
struct Notches: Shape {
    /// The space between the bars of the home screen and a notch.
    static let gap = 2.0

    /// Where they stand, as a part of the width.
    var place: Double
    /// How far from the middle of the bar they begin, in points.
    let start: Double
    /// How long each of them is.
    let length: Double
    /// The pixels of the screen.
    let grid: PixelGrid

    var animatableData: Double {
        get { place }
        set { place = newValue }
    }

    func path(in rect: CGRect) -> Path {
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
