import HoursCore

/// What is open behind the figures, so that the strip frames a length of time.
enum Opened: Hashable {
    case hours(Period.Unit)
    case attendance(Period.Unit)
    case remaining
    /// The list of the work and all other calendars, which marks the one from which it has been
    /// opened and leaves it on the strip.
    case list(marking: TitleSource?, Period.Unit)
    /// The titles of one of them, which know whether they came from the list.
    case titles(TitleSource, isFromList: Bool, Period.Unit)

    /// What the person sees of it.
    var onShow: Place.Open {
        switch self {
        case .hours(let unit): .hours(unit)
        case .attendance(let unit): .attendance(unit)
        case .remaining: .remaining
        case .list(_, let unit): .others(unit)
        case .titles(let source, _, _): source.titles(in: unit)
        }
    }

    /// The length of the period that the strip frames meanwhile.
    var unit: Period.Unit {
        switch self {
        case .hours(let unit), .attendance(let unit), .list(_, let unit), .titles(_, _, let unit):
            unit
        case .remaining: .month
        }
    }

    /// Whose titles are open, or were so before the list, or nil.
    var source: TitleSource? {
        switch self {
        case .list(let source, _): source
        case .titles(let source, _, _): source
        case .hours, .attendance, .remaining: nil
        }
    }

    /// Whether the list of the calendars is open, or comes back after the titles of one of them.
    var hasList: Bool {
        switch self {
        case .list: true
        case .titles(_, let isFromList, _): isFromList
        case .hours, .attendance, .remaining: false
        }
    }

    /// Whether it stays open when a tap on the hours of a period asks for another length of time.
    var staysForHours: Bool {
        switch self {
        case .list, .titles: true
        case .hours, .attendance, .remaining: false
        }
    }

    /// What is open when this closes: the list from which a calendar came, or the hours of the
    /// month or the year that the calendars belong to.
    var behind: Self? {
        switch self {
        case .hours, .attendance, .remaining: nil
        case .titles(_, isFromList: true, let unit): .list(marking: nil, unit)
        case .list(_, let unit), .titles(_, isFromList: false, let unit): .framing(unit)
        }
    }

    /// What is left of this for somebody who does not use days on site.
    ///
    /// Behind a rate it is the hours of the same month or year, and in a week nothing, so the strip
    /// keeps framing the same period.
    var withoutRates: Self? {
        switch self {
        case .attendance, .remaining: .framing(unit)
        case .hours, .list, .titles: self
        }
    }

    /// What is open once nobody knows the actual hours: the titles of the work close, and what lies
    /// behind them says what is wrong.
    var withoutWork: Self? { without { $0 == .work } }

    /// What is open once the list has none of the other calendars to name: the hours of its month
    /// or year, and in a week nothing.
    ///
    /// The titles of the work stay open, but no list comes back after them.
    var withoutList: Self? {
        switch self {
        case .list: behind
        case .titles(.work, _, let unit): .titles(.work, isFromList: false, unit)
        case .hours, .attendance, .remaining, .titles: self
        }
    }

    /// Creates what a tap opens, or nil for the settings, which lie above all of this.
    ///
    /// - Parameters:
    ///   - target: What has been tapped.
    ///   - last: What was open before.
    init?(_ target: Place.Open, after last: Self?) {
        let isFromList = last?.hasList == true
        switch target {
        case .hours(let unit): self = .hours(unit)
        case .attendance(let unit): self = .attendance(unit)
        case .remaining: self = .remaining
        case .others(let unit): self = .list(marking: last?.source, unit)
        case .work(let unit): self = .titles(.work, isFromList: isFromList, unit)
        case .other(let calendar, _):
            self = .titles(.calendar(calendar), isFromList: isFromList, target.unit)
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
        without { source in source.calendar.map { !others.contains($0) } ?? false }
    }

    /// Returns the same for periods of another length.
    func framing(_ unit: Period.Unit) -> Self? {
        switch self {
        case .hours: Self.framing(unit)
        case .attendance, .remaining: .attendance(unit)
        case .list(let source, _): .list(marking: source, unit)
        case .titles(let source, _, _): .titles(source, isFromList: hasList, unit)
        }
    }

    /// Returns what stays of the list or of titles after a tap on the hours of a period.
    ///
    /// They go over to its length. The hours of the period that is already framed lead one step
    /// back: from a month or a year to the week, and from the week to nothing.
    func afterTap(onHoursOf tapped: Period.Unit) -> Self? {
        guard tapped == unit else { return framing(tapped) }
        return tapped == .week ? nil : framing(.week)
    }

    /// Returns what is left when some of those whose titles can open are not there any more.
    private func without(_ isGone: (TitleSource) -> Bool) -> Self? {
        switch self {
        case .list(.some(let source), _) where isGone(source): .list(marking: nil, unit)
        case .titles(let source, _, _) where isGone(source): behind
        case .hours, .attendance, .remaining, .list, .titles: self
        }
    }
}
