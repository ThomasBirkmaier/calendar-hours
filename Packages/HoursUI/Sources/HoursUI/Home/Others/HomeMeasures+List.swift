import CoreGraphics
import HoursScreen

/// The other calendars below the rows of month and year, in a line or in a list.
extension HomeMeasures {
    /// How much wider than its texts the box of a calendar in the list is on both sides.
    static let besideCell = 8.0
    /// How far the boxes that open and close something begin above the row of the other calendars
    /// while something is open there.
    private static let above = 9.0
    /// The width of the box that closes the titles of a calendar, at the end of their line.
    private static let closing = 56.0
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
    var headOfList: CGRect { headOfList(from: topOfOpen) }
    /// The box beside the titles of a calendar that closes them, around the cross.
    var boxOfClosing: CGRect { boxOfClosing(from: topOfOpen) }
    private var topOfOpen: Double { heights.others - Self.above * text }
    private var right: Double { width - Self.side }

    /// Returns the box of the line, which leads to the list of all calendars.
    ///
    /// - Parameter isClosable: Whether its end closes something.
    /// - Returns: The box.
    func boxOfRow(isClosable: Bool) -> CGRect {
        boxOfRow(isClosable: isClosable, from: isClosable ? topOfOpen : heights.others)
    }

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

    /// Returns the boxes in which VoiceOver finds the line and what closes the titles below it.
    ///
    /// They begin where the row does, so none of them covers a part of the figure above.
    func boxesOfLine(_ others: OtherCalendars) -> [(Tap, CGRect)] {
        let line = boxOfRow(isClosable: others.closing != nil, from: heights.others)
        let found: [(Tap, CGRect)?] = [
            others.step.map { (.step($0), line) },
            others.closing?.tap.map { ($0, boxOfClosing(from: heights.others)) },
        ]
        return found.compactMap(\.self)
    }

    /// Returns the boxes in which VoiceOver finds what stands in the list and what closes it.
    ///
    /// It finds all of them, so those of the other pages share the places that this one leaves.
    func boxesOfList(_ others: OtherCalendars) -> [(Tap, CGRect)] {
        let shown = CalendarCell.page(page, of: others, in: cells.count).compactMap(\.source)
        let hidden = others.listed.filter { !shown.contains($0.id) }
        let free = cells.indices.dropFirst(shown.count)
        let share = (Double(hidden.count) / Double(max(free.count, 1))).rounded(.up)
        let shared = free.flatMap { boxOfCell($0).columns(Int(share)) }
        let calendars = others.listed.filter { shown.contains($0.id) } + hidden
        let boxes = shown.indices.map(boxOfCell) + shared
        let last = others.closing?.tap.map { ($0, headOfList(from: heights.others)) }
        return zip(calendars.map { .step($0.step) }, boxes) + [last].compactMap(\.self)
    }

    private func headOfList(from top: Double) -> CGRect {
        let foot = cells.first?.top ?? heights.strip
        return box(from: Self.side, to: right, top: top, foot: foot)
    }

    private func boxOfRow(isClosable: Bool, from top: Double) -> CGRect {
        box(
            from: Self.side,
            to: right - (isClosable ? Self.closing : 0),
            top: top,
            foot: boxOfLine.maxY,
        )
    }

    private func boxOfClosing(from top: Double) -> CGRect {
        box(from: right - Self.closing, to: right, top: top, foot: boxOfLine.maxY)
    }
}
