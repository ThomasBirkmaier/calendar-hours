import HoursCore

/// What is open behind the figures, so that the strip frames a length of time.
enum Opened: Hashable {
    case hours(Period.Unit)
    case attendance(Period.Unit)
    case remaining
    /// The titles of the work in a month or a year.
    case work(Period.Unit)
    /// The list of all other calendars.
    case others(Period.Unit)
    /// The titles of one of them, which know whether they came from the list.
    case other(CalendarID, isFromList: Bool, Period.Unit)

    /// What the person sees of it.
    var onShow: Place.Open {
        switch self {
        case .hours(let unit): .hours(unit)
        case .attendance(let unit): .attendance(unit)
        case .remaining: .remaining
        case .work(let unit): .work(unit)
        case .others(let unit): .others(unit)
        case .other(let calendar, _, _): .other(calendar, unit)
        }
    }

    /// The length of the period that the strip frames meanwhile.
    var unit: Period.Unit {
        switch self {
        case .hours(let unit), .attendance(let unit), .work(let unit), .others(let unit),
            .other(_, _, let unit):
            unit
        case .remaining: .month
        }
    }

    /// The calendar whose hours the strip shows in place of the work, or nil.
    var calendar: CalendarID? {
        if case .other(let calendar, _, _) = self { calendar } else { nil }
    }

    /// Whether the list of all other calendars is open, or comes back after one of them.
    var hasList: Bool {
        switch self {
        case .others: true
        case .other(_, let isFromList, _): isFromList
        case .hours, .attendance, .remaining, .work: false
        }
    }

    /// What is open when this closes: the list from which a calendar came, or the hours of the
    /// month or the year that the calendars and the titles of the work belong to.
    var behind: Self? {
        switch self {
        case .hours, .attendance, .remaining: nil
        case .work(let unit), .others(let unit), .other(_, isFromList: false, let unit):
            .framing(unit)
        case .other(_, isFromList: true, let unit): .others(unit)
        }
    }

    /// What is left of this for somebody who does not use days on site.
    ///
    /// Behind a rate it is the hours of the same month or year, and in a week nothing, so the strip
    /// keeps framing the same period.
    var withoutRates: Self? {
        switch self {
        case .attendance, .remaining: .framing(unit)
        case .hours, .work, .others, .other: self
        }
    }

    /// What is open once nobody knows the actual hours: the titles of the work close, and the hours
    /// of their month or year say what is wrong.
    var withoutWork: Self? { if case .work = self { behind } else { self } }

    /// What is open once the list of the other calendars has nothing to name: the hours of its
    /// month or year, and in a week nothing.
    var withoutList: Self? { if case .others = self { behind } else { self } }

    /// Creates what a tap opens, or nil for the settings, which lie above all of this, and for the
    /// titles of the work in a week, which has none.
    ///
    /// - Parameters:
    ///   - target: What has been tapped.
    ///   - last: What was open before.
    init?(_ target: Place.Open, after last: Self?) {
        switch target {
        case .hours(let unit): self = .hours(unit)
        case .attendance(let unit): self = .attendance(unit)
        case .remaining: self = .remaining
        case .work(.week): return nil
        case .work(let unit): self = .work(unit)
        case .others(let unit): self = .others(unit)
        case .other(let calendar, _):
            self = .other(calendar, isFromList: last?.hasList == true, target.unit)
        case .settings: return nil
        }
    }

    /// Returns what is open when the strip frames periods of a length and nothing more is asked
    /// for: nothing for weeks, otherwise the hours.
    static func framing(_ unit: Period.Unit) -> Self? {
        unit == .week ? nil : .hours(unit)
    }

    /// Returns what is left of this when only some calendars are other calendars.
    func among(_ others: Set<CalendarID>) -> Self? {
        if case .other(let calendar, _, _) = self, !others.contains(calendar) {
            behind
        } else {
            self
        }
    }

    /// Returns the same for periods of another length.
    func framing(_ unit: Period.Unit) -> Self? {
        switch self {
        case .hours: Self.framing(unit)
        case .attendance, .remaining: .attendance(unit)
        case .work: unit == .week ? nil : .work(unit)
        case .others: .others(unit)
        case .other(let calendar, _, _): .other(calendar, isFromList: hasList, unit)
        }
    }
}
