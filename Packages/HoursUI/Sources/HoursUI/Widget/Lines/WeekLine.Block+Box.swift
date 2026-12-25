import CoreGraphics
import HoursScreen

extension WeekLine.Block {
    /// What stays free at both sides of a day.
    private static let air = 1.0

    /// Returns the box of the day on a line, whose edges lie between two pixels.
    func box(on line: CGRect, _ grid: PixelGrid) -> CGRect {
        let first = grid.edge(near: line.minX + line.width * start + Self.air)
        let last = grid.edge(near: line.minX + line.width * (start + length) - Self.air)
        return CGRect(
            x: first,
            y: line.minY,
            width: max(last - first, grid.width(LineWidth.hair)),
            height: line.height,
        )
    }
}
