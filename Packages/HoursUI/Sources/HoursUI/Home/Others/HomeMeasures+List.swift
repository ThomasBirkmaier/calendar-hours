import CoreGraphics
import HoursScreen

/// The other calendars below the rows of month and year, in a line or in a list.
extension HomeMeasures {
    /// How much wider than its texts the box of a calendar in the list is on both sides.
    static let besideCell = 8.0
    /// How far the box that closes the list begins above the row of the other calendars.
    private static let aboveList = 9.0
    /// The parts of a row above the strip at which it begins to be seen, and at which all of it is.
    private static let isSeen = 0.2...1.0

    /// The box of the line, whose texts stand on the same foot as the name of the period.
    var boxOfLine: CGRect {
        let half = heights.calendars - OnMiddle.foot * text - heights.others
        return box(
            from: columns.left,
            to: columns.right + OthersRow.end,
            top: heights.others,
            foot: heights.others + half + half,
        )
    }

    /// The box that closes the list, across the whole window and down to the first calendars.
    var headOfList: CGRect { headOfList(from: heights.others - Self.aboveList * text) }

    /// Returns the box of a place in the list, or an empty one where there is none.
    func boxOfCell(_ index: Int) -> CGRect {
        guard cells.indices.contains(index) else { return .zero }
        return CGRect(cells[index]).insetBy(dx: -Self.besideCell, dy: 0)
    }

    /// Returns how much is seen of a place in the list, from 0 to 1.
    ///
    /// On the way into a year with fewer calendars the strip rises over the last rows before they
    /// go.
    func strengthOfCell(_ index: Int) -> Double {
        guard cells.indices.contains(index) else { return 0 }
        let cell = cells[index]
        let part = (heights.strip - cell.top) / cell.height
        return part.part(of: Self.isSeen) * strengthOfOthers
    }

    /// Returns the boxes in which VoiceOver finds the calendars of the list and what closes it.
    ///
    /// It finds all calendars, so those of the other pages share the places that this one leaves.
    func boxesOfList(_ others: OtherCalendars) -> [(Tap, CGRect)] {
        let shown = CalendarCell.page(page, of: others, in: cells.count).compactMap(\.calendar)
        let hidden = others.all.filter { !shown.contains($0.id) }
        let free = cells.indices.dropFirst(shown.count)
        let share = (Double(hidden.count) / Double(max(free.count, 1))).rounded(.up)
        let rest = free.flatMap { boxOfCell($0).columns(Int(share)) }
        let calendars = others.all.filter { shown.contains($0.id) } + hidden
        let boxes = shown.indices.map(boxOfCell) + rest
        let closing = others.closing?.tap.map { ($0, headOfList(from: heights.others)) }
        return zip(calendars.map { .step($0.step) }, boxes) + [closing].compactMap(\.self)
    }

    private func headOfList(from top: Double) -> CGRect {
        let foot = cells.first?.top ?? heights.strip
        return box(from: Self.side, to: width - Self.side, top: top, foot: foot)
    }
}
