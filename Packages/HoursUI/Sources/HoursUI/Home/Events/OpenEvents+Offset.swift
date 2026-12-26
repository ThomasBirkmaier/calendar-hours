import HoursCore
import HoursScreen

extension OpenEvents {
    /// Returns how far the list reaches once another title is open in it, or none any more.
    ///
    /// The lines of the titles below the open one are not needed, because hundreds can stand there
    /// that nobody has seen yet.
    ///
    /// - Parameters:
    ///   - reach: How far the list was scrolled before, and how much of it lay below.
    ///   - last: The title that was open then, or nil.
    /// - Returns: The same offset with what lies below it now, less than 0 beyond the end.
    func reach(from reach: ScrollReach, after last: EventTitle?) -> ScrollReach {
        let more = grid.height(of: rows(below: openTitle)) - grid.height(of: rows(below: last))
        return ScrollReach(offset: reach.offset, rest: reach.rest + more)
    }

    /// Returns how far the list is scrolled to show the title that is open.
    ///
    /// - Parameters:
    ///   - reach: How far the list is scrolled, and how much of it lies below.
    ///   - name: How many lines the name of the calendar takes above the list, or 0.
    ///   - lines: Returns how many lines the row of a title has.
    /// - Returns: Only as far as needed to see the title with its events, and never beyond the end
    ///   of the list.
    func offset(in reach: ScrollReach, below name: Int, _ lines: (TitleRow) -> Int) -> Double {
        let (titles, open, end) = (
            page.titles.content ?? [], openTitle, reach.offset + reach.rest,
        )
        guard let place = titles.firstIndex(where: { $0.id == open }) else {
            return max(min(reach.offset, end), 0)
        }
        let top = grid.height(of: titles[..<place].map(lines))
        let foot =
            top + grid.height(ofRow: lines(titles[place])) + grid.height(of: rows(below: open))
        let offset = grid.offset(from: reach.offset, showing: top, to: foot, below: name)
        return max(min(offset, end), 0)
    }

    /// Returns how many lines the rows of all events of a title have.
    private func rows(below title: EventTitle?) -> [Int] {
        let row = page.titles.content?.first { $0.id == title }
        return Array(repeating: 1, count: row?.count ?? 0)
    }
}
