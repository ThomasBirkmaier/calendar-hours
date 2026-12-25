import SwiftUI

/// A level bar that begins at the left edge and fills a part of the width.
struct Bar: Shape {
    /// The corners have this part of the height.
    private static let corner = 0.25

    /// How much of the width it fills.
    var part: Double
    /// How thick it is, in points.
    let thickness: Double
    /// The pixels of the screen.
    let grid: PixelGrid

    var animatableData: Double {
        get { part }
        set { part = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let width = grid.edge(near: rect.width * min(part, 1))
        guard width > 0 else { return Path() }
        let box = grid.level(rect.midY, from: rect.minX, to: rect.minX + width, width: thickness)
        return Path(
            roundedRect: box,
            cornerRadius: min(thickness * Self.corner, width.half),
            style: .circular,
        )
    }
}
