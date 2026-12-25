import HoursScreen
import SwiftUI

/// The days of a week as blocks one after the other: filled, or as outlines.
struct DayBlocks: Shape {
    private static let corner = 3.0

    /// The days.
    let blocks: [WeekLine.Block]
    /// Whether only the outlines are drawn.
    let isOutline: Bool
    /// The pixels of the screen.
    let grid: PixelGrid

    private static func add(_ box: CGRect, corner: Double, to path: inout Path) {
        let radius = min(corner, Double(box.width).half)
        let size = CGSize(width: radius, height: radius)
        path.addRoundedRect(in: box, cornerSize: size, style: .circular)
    }

    func path(in rect: CGRect) -> Path {
        Path { path in
            for block in blocks {
                let box = block.box(on: rect, grid)
                Self.add(box, corner: Self.corner, to: &path)
                // A day of a few minutes has no room for an inner edge, so it is filled.
                let line = grid.width(LineWidth.plain)
                guard isOutline, box.width > line + line else { continue }
                let inner = box.insetBy(dx: line, dy: line)
                Self.add(inner, corner: Self.corner - line, to: &path)
            }
        }
    }
}
