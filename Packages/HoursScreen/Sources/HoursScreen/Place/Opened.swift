import HoursCore

/// What is open behind the figures, so that the strip frames a length of time.
enum Opened: Hashable {
    case hours(Period.Unit)
    case attendance(Period.Unit)
    case remaining
    case others(Others, Period.Unit)

    /// What is open of the other calendars: the list of all, one of them, or both.
    enum Others: Hashable {
        case list
        case calendar(CalendarID, isInList: Bool)
    }

    /// What the person sees of it: the events of a calendar rather than the list below which they
    /// stand.
    var onShow: Place.Open {
        switch self {
        case .hours(let unit): .hours(unit)
        case .attendance(let unit): .attendance(unit)
        case .remaining: .remaining
        case .others(_, let unit): calendar.map { .other($0, unit) } ?? .others(unit)
        }
    }

    /// The other calendar whose events are open, or nil.
    var calendar: CalendarID? {
        if case .others(.calendar(let calendar, _), _) = self { calendar } else { nil }
    }

    /// Whether the list of all other calendars is on show.
    var showsList: Bool {
        switch self {
        case .others(.list, _): true
        case .others(.calendar(_, let isInList), _): isInList
        default: false
        }
    }

    /// What stays open when this closes: the list below a calendar, or the hours of the month or
    /// the year that the calendars belong to.
    var behind: Self? {
        guard case .others(_, let unit) = self else { return nil }
        return .others(nil, showsList: calendar != nil && showsList, in: unit)
    }

    /// What is left of this for somebody who does not use days on site.
    ///
    /// Behind a rate it is the hours of the same month or year, and in a week nothing, so the strip
    /// keeps framing the same period.
    var withoutRates: Self? {
        switch self {
        case .attendance, .remaining: .framing(onShow.unit)
        default: self
        }
    }

    /// Returns what is open of the other calendars, or what is on show without them when it is
    /// neither one of them nor the list.
    static func others(
        _ calendar: CalendarID?,
        showsList: Bool,
        in unit: Period.Unit,
    ) -> Self? {
        if let calendar { return .others(.calendar(calendar, isInList: showsList), unit) }
        return showsList ? .others(.list, unit) : .framing(unit)
    }

    /// Returns what is open when the strip frames periods of a length and nothing more is asked
    /// for: nothing for weeks, otherwise the hours.
    static func framing(_ unit: Period.Unit) -> Self? {
        unit == .week ? nil : .hours(unit)
    }

    /// Returns what is left of this when only some calendars are without a role on the device.
    func among(_ others: Set<CalendarID>) -> Self? {
        guard case .others(_, let unit) = self else { return self }
        let left = calendar.flatMap { others.contains($0) ? $0 : nil }
        return .others(left, showsList: showsList && !others.isEmpty, in: unit)
    }

    /// Returns the same for periods of another length.
    func framing(_ unit: Period.Unit) -> Self? {
        switch self {
        case .hours: Self.framing(unit)
        case .attendance, .remaining: .attendance(unit)
        case .others(let others, _): .others(others, unit)
        }
    }
}
