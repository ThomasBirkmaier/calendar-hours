/// The room of the rows of the days while everything rests in one arrangement.
struct RowSpace {
    /// The left edge of the rows, at which the names of the days begin.
    let left: Double
    /// Where the times of day begin and end.
    let times: ClosedRange<Double>
    /// The right edge of the rows, at which the hours of the days end.
    let right: Double
    /// Whether the days always stand.
    let isWide: Bool

    /// From when to when the times of day go at least, in hours.
    var usual: ClosedRange<Double> {
        isWide ? Design.StandingDay.usual : Design.DayTime.usual
    }
}

extension RowSpace {
    /// Creates the room on the leaf of the week in an arrangement.
    init(_ arrangement: Arrangement, in room: Room) {
        let leaf =
            switch arrangement {
            case .column: room.leaf
            case .page: room.restOfPage.week
            case .sheet: room.restOfSheet.week
            }
        self.init(
            left: leaf.left,
            times: room.times(from: leaf.left, to: leaf.right),
            right: leaf.right,
            isWide: arrangement.isWide,
        )
    }
}

extension WeekSpace {
    /// How much is seen of what stands beside the rows only where the days always stand, and not
    /// while these go to another arrangement.
    var notes: Double {
        let way = room.arrangementWay(pose)
        return way.hasPlacesOfPage ? way.notes : 0
    }

    /// The room of the rows at rest in the arrangement in which these are now or will soon be, for
    /// what is seen only where the days always stand.
    var restOfRows: RowSpace {
        RowSpace(room.arrangementWay(pose).hasPlacesOfSheet ? .sheet : .page, in: room)
    }

    /// Returns what stands in the rows of a week now, from what stands there at rest in each
    /// arrangement.
    ///
    /// All that depends on the widths of texts is decided for each arrangement by itself. On the
    /// way from one to the next, what both have goes to its new place, and anything else comes or
    /// goes. So nothing changes its mind there.
    func rows(_ atRest: (RowSpace) -> WeekRows) -> WeekRows {
        let way = room.arrangementWay(pose)
        func rows(_ arrangement: Arrangement) -> WeekRows {
            atRest(RowSpace(arrangement, in: room))
        }
        guard way.sheet < 1 else { return rows(.sheet) }
        guard way.page > 0 else { return rows(.column) }
        let ofPage =
            way.page < 1
            ? rows(.column).mixed(with: rows(.page), rowsToPage(way), daysOffToPage(way))
            : rows(.page)
        let toSheet = rowsToSheet(way)
        return way.sheet > 0 ? ofPage.mixed(with: rows(.sheet), toSheet, toSheet) : ofPage
    }

    /// Returns how the rows go from the column to the page.
    private func rowsToPage(_ way: ArrangementWay) -> WeekChange {
        WeekChange(
            part: way.halves,
            last: 1 - way.page.part(of: Design.PageWay.ofWeekGoes),
            next: way.page.part(of: Design.PageWay.ofWeekComes),
        )
    }

    /// Returns how the dots of days off go there, with what stands behind them.
    ///
    /// They are seen all the way as far as the week was still a line, from which they come to their
    /// new places without a stop in the rows of the column.
    private func daysOffToPage(_ way: ArrangementWay) -> WeekChange {
        let rows = rowsToPage(way)
        let open = pose.opening.clamped(to: 0...1)
        return WeekChange(
            part: rows.part,
            last: rows.last,
            next: 1 - (1 - rows.next) * rows.last.mixed(with: 1, open),
        )
    }

    /// Returns how they go from there to the sheet.
    private func rowsToSheet(_ way: ArrangementWay) -> WeekChange {
        WeekChange(
            part: way.leaves,
            last: 1 - way.sheet.part(of: Design.SheetWay.ofWeekGoes),
            next: way.sheet.part(of: Design.SheetWay.ofWeekComes),
        )
    }
}
