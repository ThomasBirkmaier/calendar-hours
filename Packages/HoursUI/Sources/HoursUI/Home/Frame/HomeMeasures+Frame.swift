import CoreGraphics
import HoursCore
import HoursScreen

extension HomeMeasures {
    /// From the edge of the window to the frame of a figure and to its box for a finger.
    static let side = 8.0

    /// The frame of the open hours of the week: how far it reaches above the headline and below the
    /// foot of the figure.
    private static let head = 21.0
    private static let foot = 13.0

    private var footOfYear: Double { heights.month + heights.row + heights.row }

    /// Returns where the frame of an open figure lies, or nil when the step opens none.
    func frame(of figure: Step) -> CGRect? {
        guard case .tap(let open) = figure else { return nil }
        let top = heights.headline - Self.head * text
        return switch open {
        case .hours(.week): hours(from: top, to: heights.figure + Self.foot * text)
        case .attendance(.week): rate(from: top, to: heights.month)
        case .hours(.month): hours(from: heights.month, to: heights.month + heights.row)
        case .attendance(.month): rate(from: heights.month, to: heights.month + heights.row)
        case .hours(.year): hours(from: heights.month + heights.row, to: footOfYear)
        case .attendance(.year): rate(from: heights.month + heights.row, to: footOfYear)
        default: nil
        }
    }

    /// Returns a box in the column of the hours.
    private func hours(from top: Double, to foot: Double) -> CGRect {
        box(from: Self.side, to: columns.line, top: top, foot: foot)
    }

    /// Returns a box in the column of the days on site.
    private func rate(from top: Double, to foot: Double) -> CGRect {
        box(from: columns.line, to: width - Self.side, top: top, foot: foot)
    }

    /// Returns the box between four edges.
    func box(from left: Double, to right: Double, top: Double, foot: Double) -> CGRect {
        CGRect(x: left, y: top, width: max(right - left, 0), height: max(foot - top, 0))
    }
}
