import CoreGraphics
import HoursScreen

extension WeekLine.Block {
    /// Returns the box of the day on a line, whose edges lie between two pixels.
    ///
    /// - Parameters:
    ///   - line: Where the days lie, all the way to the end of the scale.
    ///   - air: What stays free at both sides of a day.
    ///   - grid: The pixels of the screen.
    /// - Returns: The box, which has a width even for a few minutes.
    func box(on line: CGRect, air: Double, _ grid: PixelGrid) -> CGRect {
        let first = grid.edge(near: line.minX + line.width * start + air)
        let last = grid.edge(near: line.minX + line.width * (start + length) - air)
        return CGRect(
            x: first,
            y: line.minY,
            width: max(last - first, grid.width(LineWidth.hair)),
            height: line.height,
        )
    }
}
