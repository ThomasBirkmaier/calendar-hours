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

    /// Returns the places of the calendars on a sheet, and the one that leads to more of them.
    func boxes(of lineup: OthersLineup) -> [(Tap, CGRect)] {
        let calendars = zip(lineup.figures, places.dropFirst())
            .map { (Tap.step($0.step), CGRect($1)) }
        guard let more = lineup.line?.rest?.tap, let last = places.last else { return calendars }
        return calendars + [(more, CGRect(last))]
    }
}
