import HoursCore

/// The calendars that have the strip in place of the work: one, or several while one gives way to
/// another.
struct CalendarMix: Hashable {
    /// No calendar.
    static let empty = Self(named: nil, parts: [:])

    /// The one that the person has opened last, of which the figures tell, or nil while none is
    /// seen.
    let named: CalendarID?
    /// How far each has come, together 1 except for the first one on its way.
    let parts: [CalendarID: Double]

    /// How far all of them have come together.
    var whole: Double { parts.values.reduce(0, +) }
}

extension CalendarMix {
    /// Creates the mix at rest with one calendar.
    init(of calendar: CalendarID) {
        self.init(named: calendar, parts: [calendar: 1])
    }
}
