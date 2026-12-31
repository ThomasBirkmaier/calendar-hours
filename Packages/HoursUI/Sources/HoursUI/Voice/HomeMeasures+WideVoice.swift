import CoreGraphics
import HoursScreen

extension HomeMeasures {
    /// Returns where a figure lies, also when it has nothing to tap, or nil where it has no place.
    ///
    /// - Parameters:
    ///   - subject: What the figure tells of.
    ///   - figures: The boxes of all figures that can be tapped.
    ///   - days: Where the rows of the days lie.
    /// - Returns: The box.
    func box(
        of subject: SpokenHome.Element.Subject,
        among figures: [FigureBox],
        _ days: [DayPlace],
    ) -> CGRect? {
        switch subject {
        case .hours, .onSite:
            wide?.box(of: subject).map { CGRect($0) }
                ?? figures.first { $0.id == subject }?.box
        case .day(let day): days.first { $0.id == day }.map { CGRect($0.box) }
        case .dayKey:
            places.isEmpty ? boxOfLine : places.map(CGRect.init).reduce(.null) { $0.union($1) }
        }
    }

    /// Returns the boxes of the other calendars and of what opens and closes them.
    ///
    /// - Parameters:
    ///   - others: The other calendars.
    ///   - lineup: Those of them that have room in their line or on a sheet.
    ///   - taps: What their elements do, in their order.
    /// - Returns: The boxes, each with what a tap in it does.
    func boxes(
        of others: OtherCalendars,
        _ lineup: OthersLineup?,
        for taps: [Tap],
    ) -> [(Tap, CGRect)] {
        if others.isListed { return boxesOfList(others) }
        guard others.isPaged else { return boxesOfLine(others) }
        if let lineup, !places.isEmpty { return boxes(of: lineup) }
        let line = box(
            from: columns.left,
            to: columns.right,
            top: heights.others,
            foot: boxOfLine.maxY,
        )
        return Array(zip(taps, line.columns(taps.count)))
    }

    /// Returns the places of the calendars on a sheet, and the one that leads to more of them.
    private func boxes(of lineup: OthersLineup) -> [(Tap, CGRect)] {
        let calendars = zip(lineup.figures, places.dropFirst())
            .map { (Tap.step($0.step), CGRect($1)) }
        guard let more = lineup.rest?.tap, let last = places.last else { return calendars }
        return calendars + [(more, CGRect(last))]
    }
}
