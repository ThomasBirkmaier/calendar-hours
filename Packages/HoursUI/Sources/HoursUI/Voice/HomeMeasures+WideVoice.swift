import CoreGraphics
import HoursScreen

/// What VoiceOver finds only where the days of the week always stand.
extension HomeMeasures {
    /// Returns where something lies that has nothing to tap, or nil where it has no place.
    func box(of subject: SpokenHome.Element.Subject, _ days: [DayPlace]) -> CGRect? {
        switch subject {
        case .hoursOfWeek: (wide?.hoursOfWeek).map { CGRect($0) }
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
