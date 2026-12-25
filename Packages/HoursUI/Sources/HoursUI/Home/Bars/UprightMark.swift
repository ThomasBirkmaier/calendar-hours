import SwiftUI

/// An upright line across a bar.
struct UprightMark: Shape {
    /// Where its middle stands, as a part of the width.
    var place: Double
    /// How wide it is, in points.
    let width: Double
    /// How high it is, in points.
    let height: Double
    /// The pixels of the screen.
    let grid: PixelGrid

    var animatableData: Double {
        get { place }
        set { place = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let box = grid.upright(
            rect.minX + rect.width * place,
            from: rect.midY - height.half,
            to: rect.midY + height.half,
            width: width,
        )
        return Path(box)
    }
}
