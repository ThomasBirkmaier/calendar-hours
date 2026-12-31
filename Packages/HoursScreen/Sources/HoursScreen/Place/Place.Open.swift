public import HoursCore

extension Place.Open {
    /// Whether the settings are open, with a question or without one.
    var isSettings: Bool { if case .settings = self { true } else { false } }

    /// The other calendar whose titles are open, or nil.
    public var calendar: CalendarID? {
        if case .other(let calendar, _) = self { calendar } else { nil }
    }

    /// The length of the period that the strip frames meanwhile.
    var unit: Period.Unit {
        switch self {
        case .hours(let unit), .attendance(let unit), .work(let unit), .others(let unit),
            .other(_, let unit):
            unit
        case .remaining: .month
        case .settings: .year
        }
    }
}
