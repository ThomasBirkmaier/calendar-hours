import SwiftUI

/// A line with round corners just inside of a box, which can be on its way to another box.
struct FrameShape: Shape {
    private static let corner = 12.0

    /// The box around which the frame lies.
    var box: CGRect
    /// The pixels of the screen.
    let grid: PixelGrid

    var animatableData: CGRect.AnimatableData {
        get { box.animatableData }
        set { box.animatableData = newValue }
    }

    func path(in _: CGRect) -> Path {
        // The line lies on the hairlines between the rows and takes their place.
        let half = grid.width(LineWidth.hair).half
        let line = { grid.edge(around: $0, width: LineWidth.hair) + half }
        let start = CGPoint(x: line(box.minX), y: line(box.minY))
        let size = CGSize(
            width: max(line(box.maxX) - start.x, 0),
            height: max(line(box.maxY) - start.y, 0),
        )
        return Path(
            roundedRect: CGRect(origin: start, size: size),
            cornerRadius: Self.corner,
            style: .circular,
        )
    }
}
