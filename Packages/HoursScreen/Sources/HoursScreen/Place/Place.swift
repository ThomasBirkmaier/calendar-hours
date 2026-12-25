public import HoursCore

/// Where the person is in the app.
///
/// There is nothing else to navigate.
public struct Place: Hashable, Sendable {
    /// What is open.
    ///
    /// It is one value, so two things can never be open at once.
    public enum Open: Hashable, Sendable {
        /// What the actual hours and the target hours are made of: the days of a week, the weeks of
        /// a month or the months of a year.
        case hours(Period.Unit)
        /// The days behind the attendance rate.
        case attendance(Period.Unit)
        /// The weekdays of the month and what they mean for the on-site goal.
        case remaining
        /// The totals of all other calendars.
        case others(Period.Unit)
        /// The events of one other calendar.
        case other(CalendarID, Period.Unit)
        /// The settings, with one of their questions open or none.
        case settings(Question?)
    }

    /// The questions that the settings ask.
    public enum Question: Hashable, Sendable {
        /// Which calendars hold this.
        case calendars(CalendarRole)
        /// Which titles belong to the list.
        case titles(TitleList)
        /// The weekly targets and their months.
        case targets
        /// The on-site goal.
        case goal
    }

    /// The day that says which week, which month and which year the person reads or goes to.
    ///
    /// As long as the strip frames weeks, it is today in the week of today and the Thursday of any
    /// other one, also when the person has chosen another day.
    public internal(set) var day: Day
    /// What is open, or nil at rest.
    ///
    /// Only `show` sets it, so no rate can be open for somebody who does not use days on site. The
    /// question for the goal can: it belongs to the settings on show, which can be ahead of the
    /// figures, and `SettingsPage` leaves it out without a commute title.
    public private(set) var open: Open?
    /// The day whose events are on show, above what is open, or nil.
    public internal(set) var shownDay: Day?
    /// Whether the rules by which the app counts are on show, above everything else.
    public internal(set) var showsRules = false
    /// Whether days on site are counted, so that there are rates, a goal and the days behind them.
    public private(set) var countsDaysOnSite: Bool

    /// The length of the period that the strip frames and that a step in time moves by.
    public var unit: Period.Unit { open?.unit ?? .week }

    /// Creates the place in the week of today with nothing open.
    init(today: Day, countsDaysOnSite: Bool) {
        day = today
        self.countsDaysOnSite = countsDaysOnSite
    }

    /// Returns the period of a length that the person reads.
    func period(_ unit: Period.Unit) -> Period {
        Period(unit, containing: day)
    }

    /// Closes what is open about something that is no longer known, and notes whether days on site
    /// are counted.
    ///
    /// The question for the goal closes with them. The person stays in the same week, month or
    /// year.
    mutating func follow(_ facts: Facts) {
        let losesGoal = countsDaysOnSite && !facts.countsDaysOnSite && open == .settings(.goal)
        countsDaysOnSite = facts.countsDaysOnSite
        show(losesGoal ? .settings(nil) : open?.left(by: facts))
    }

    /// Opens something, or what is left of it without days on site.
    private mutating func show(_ target: Open?) {
        open = countsDaysOnSite ? target : target?.withoutRates
    }
}

extension Place {
    /// Opens something, or closes it when it is open.
    ///
    /// The settings also close when one of their questions is open.
    mutating func tap(_ target: Open) {
        shownDay = nil
        let closesSettings = target == .settings(nil) && open?.isSettings == true
        show(closesSettings || open == target ? target.behind : target)
    }

    /// Goes to the day of today and keeps open what is open.
    mutating func goToToday(_ today: Day) {
        shownDay = nil
        day = today
    }

    /// Opens the hours of the week that holds a day.
    mutating func openHours(of day: Day) {
        self.day = day
        show(.hours(.week))
        shownDay = nil
    }

    /// Goes back one step.
    ///
    /// It leads from the rules to what lies below them, from a day to what is open, from one
    /// calendar to the list of all, and at last to rest.
    mutating func goBack() {
        if showsRules {
            showsRules = false
        } else if shownDay != nil {
            shownDay = nil
        } else if case .other(_, let unit) = open {
            show(.others(unit))
        } else {
            show(open?.behind)
        }
    }

    /// Moves by a number of the weeks, months or years that the strip frames.
    ///
    /// It leads to the week of today or to the first week of another month or year.
    mutating func move(by count: Int, today: Day) {
        shownDay = nil
        day = Weeks.entry(to: period(unit).advanced(by: count), today: today)
    }

    /// Lets the strip frame periods of a length and keeps open what is open, now for that length.
    ///
    /// The settings always stand above a year.
    mutating func frame(_ unit: Period.Unit) {
        guard unit != self.unit else { return }
        shownDay = nil
        let next: Open? =
            switch open {
            case .hours, nil: Open.framing(unit)
            case .attendance, .remaining: .attendance(unit)
            case .others: .others(unit)
            case .other(let calendar, _): .other(calendar, unit)
            case .settings: open
            }
        show(next)
    }
}

extension Place.Open {
    /// Whether the settings are open, with a question or without one.
    var isSettings: Bool { if case .settings = self { true } else { false } }

    /// The calendar whose hours the strip shows in place of the work, or nil.
    var calendar: CalendarID? { if case .other(let calendar, _) = self { calendar } else { nil } }

    /// The length of the period that the strip frames meanwhile.
    var unit: Period.Unit {
        switch self {
        case .hours(let unit), .attendance(let unit), .others(let unit), .other(_, let unit): unit
        case .remaining: .month
        case .settings: .year
        }
    }

    /// What stays open when this closes, so that the strip still frames the same month or year and
    /// a question leaves the settings open.
    var behind: Self? {
        switch self {
        case .settings(.some): .settings(nil)
        case .others(let unit), .other(_, let unit): .framing(unit)
        default: nil
        }
    }

    /// What is left of this for somebody who does not use days on site.
    ///
    /// Behind a rate it is the hours of the same month or year, and in a week nothing, so the strip
    /// keeps framing the same period.
    var withoutRates: Self? {
        switch self {
        case .attendance, .remaining: .framing(unit)
        default: self
        }
    }

    /// Returns what is open when the strip frames periods of a length and nothing more is asked
    /// for: nothing for weeks, otherwise the hours.
    static func framing(_ unit: Period.Unit) -> Self? {
        unit == .week ? nil : .hours(unit)
    }

    /// Returns what is left of this by what is known, or nil when that is nothing.
    ///
    /// Another device can give a calendar a role while its events are open here. It is no other
    /// calendar any more then, so what lies behind it comes. In the same way it can take the last
    /// commute title away while an attendance rate is open.
    func left(by facts: Facts) -> Self? {
        if let calendar, facts.hasRole(calendar) { return behind }
        return facts.countsDaysOnSite ? self : withoutRates
    }
}
