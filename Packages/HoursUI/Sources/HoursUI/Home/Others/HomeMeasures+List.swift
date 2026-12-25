import CoreGraphics
import HoursScreen

/// The list of all calendars below the rows of month and year.
extension HomeMeasures {
    /// How much wider than its texts the box of a calendar is on both sides.
    static let besideCell = 8.0
    /// The box that closes the list: how far it begins above the row of the other calendars, and
    /// how high it is.
    private static let aboveList = 9.0
    private static let header = 44.0

    /// The box that closes the list, across the whole window.
    var headOfList: CGRect {
        let top = heights.others - Self.aboveList
        return box(from: Self.side, to: width - Self.side, top: top, foot: top + Self.header)
    }

    /// Returns the box of a place in the list, or an empty one where there is none.
    func boxOfCell(_ index: Int) -> CGRect {
        guard cells.indices.contains(index) else { return .zero }
        return CGRect(cells[index]).insetBy(dx: -Self.besideCell, dy: 0)
    }

    /// Returns the boxes in which VoiceOver finds the calendars of the list and what closes it.
    ///
    /// It finds all calendars, so those without a place share the last one.
    ///
    /// - Parameter count: How many calendars there are, and one more for what closes the list.
    /// - Returns: The boxes, the one that closes the list at the end.
    func boxesOfList(for count: Int) -> [CGRect] {
        let calendars = count - 1
        let whole = cells.indices.map(boxOfCell)
        let foot = whole.first.map { Double($0.minY) } ?? heights.strip
        let head = box(from: Self.side, to: width - Self.side, top: heights.others, foot: foot)
        guard calendars > whole.count, let last = whole.last else {
            return whole.prefix(calendars) + [head]
        }
        return whole.dropLast() + last.columns(calendars - whole.count + 1) + [head]
    }
}
