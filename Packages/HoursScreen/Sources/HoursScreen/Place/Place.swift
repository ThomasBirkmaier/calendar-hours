public import HoursCore

/// Where the person is in the app.
///
/// There is nothing else to navigate.
public struct Place: Hashable, Sendable {
    /// What can be tapped so that it opens, and what is on show then.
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

    /// What lies above the figures and hides what is open there.
    private enum Cover: Hashable {
        case settings(Question?)
        /// The events of a day.
        case day(Day)
    }

    /// The day that says which week, which month and which year the person reads or goes to.
    ///
    /// As long as the strip frames weeks, it is today in the week of today and the Thursday of any
    /// other one, also when the person has chosen another day.
    public internal(set) var day: Day
    /// Whether the rules by which the app counts are on show, above everything else.
    public internal(set) var showsRules = false
    /// Whether days on site are counted, so that there are rates, a goal and the days behind them.
    public private(set) var countsDaysOnSite: Bool

    /// What is open behind the figures, also while something lies above it, or nil at rest.
    ///
    /// No rate is open for somebody who does not use days on site. The question for the goal can
    /// be: it belongs to the settings on show, which can be ahead of the figures, and
    /// `SettingsPage` leaves it out without a commute title.
    private var opened: Opened?
    private var cover: Cover?

    /// What is open, or nil at rest.
    ///
    /// The settings lie above what was open before them, and that is open again after them.
    public var open: Open? {
        if case .settings(let question) = cover { .settings(question) } else { opened?.onShow }
    }

    /// Whether the list of all other calendars is on show, also below one of them that is open.
    public var showsList: Bool { !isInSettings && opened?.showsList == true }

    /// The day whose events are on show, above what is open, or nil.
    public var shownDay: Day? { if case .day(let day) = cover { day } else { nil } }

    /// The length of the period that the strip frames and that a step in time moves by.
    public var unit: Period.Unit { open?.unit ?? .week }

    /// Whether the settings are open, with a question or without one.
    var isInSettings: Bool { if case .settings = cover { true } else { false } }

    /// Creates the place in the week of today with nothing open.
    init(today: Day, countsDaysOnSite: Bool) {
        day = today
        self.countsDaysOnSite = countsDaysOnSite
    }

    /// Returns the period of a length that the person reads.
    func period(_ unit: Period.Unit) -> Period {
        Period(unit, containing: day)
    }
}

extension Place {
    /// Closes what the calendars or the settings do not know any more, also below the settings.
    ///
    /// The person stays in the same week, month or year. As long as nothing is known of the
    /// calendars, nothing of them closes.
    mutating func follow(_ facts: Facts) {
        if facts.countsDaysOnSite != countsDaysOnSite {
            count(daysOnSite: facts.countsDaysOnSite)
        }
        if let others = facts.otherCalendars.content { opened = opened?.among(others) }
    }

    /// Notes whether days on site are counted.
    ///
    /// When they no longer are, what is open about them closes, also the question for the goal.
    mutating func count(daysOnSite isCounted: Bool) {
        countsDaysOnSite = isCounted
        guard !isCounted else { return }
        opened = opened?.withoutRates
        if cover == .settings(.goal) { cover = .settings(nil) }
    }
}

extension Place {
    /// Opens something, or closes it when it is open.
    ///
    /// The settings also close when one of their questions is open. The list of all other calendars
    /// and one of them do not close one another. What is open for another length of time does not
    /// close either, but goes over to this one.
    mutating func tap(_ target: Open, today: Day) {
        hideDay()
        if isInSettings, !target.isSettings {
            // No figure below the settings is marked as open, so what is tapped there opens.
            closeSettings(today)
            opened = nil
        }
        switch target {
        case .settings(nil) where isInSettings: closeSettings(today)
        case .settings(let question):
            cover = .settings(cover == .settings(question) ? nil : question)
        case .hours(let unit): toggle(.hours(unit))
        case .attendance(let unit): toggle(.attendance(unit))
        case .remaining: toggle(.remaining)
        case .others(let unit):
            let closes = showsList && unit == self.unit
            opened = .others(opened?.calendar, showsList: !closes, in: unit)
        case .other(let calendar, _):
            let closes = opened?.calendar == calendar && target.unit == unit
            opened = .others(closes ? nil : calendar, showsList: showsList, in: target.unit)
        }
    }

    /// Goes to the day of today and keeps open what is open.
    mutating func goToToday(_ today: Day) {
        hideDay()
        day = today
    }

    /// Opens the hours of the week that holds a day.
    mutating func openHours(of day: Day) {
        self.day = day
        (cover, opened) = (nil, .hours(.week))
    }

    /// Shows the events of a day.
    mutating func show(_ day: Day) {
        cover = .day(day)
    }

    /// Hides the events of a day.
    mutating func hideDay() {
        if shownDay != nil { cover = nil }
    }

    /// Goes back one step.
    ///
    /// It leads from the rules to what lies below them, from a day to what is open, from the
    /// settings to what was open before them, from one calendar to the list of all when that is
    /// open, and at last to rest.
    mutating func goBack(today: Day) {
        if showsRules {
            showsRules = false
        } else if shownDay != nil {
            hideDay()
        } else if cover == .settings(nil) {
            closeSettings(today)
        } else if isInSettings {
            cover = .settings(nil)
        } else {
            opened = opened?.behind
        }
    }

    /// Moves by a number of the weeks, months or years that the strip frames.
    ///
    /// It leads to the week of today or to the first week of another month or year.
    mutating func move(by count: Int, today: Day) {
        hideDay()
        day = Weeks.entry(to: period(unit).advanced(by: count), today: today)
    }

    /// Lets the strip frame periods of a length and keeps open what is open, now for that length.
    ///
    /// The settings always stand above a year.
    mutating func frame(_ unit: Period.Unit) {
        guard unit != self.unit, !isInSettings else { return }
        hideDay()
        opened = opened == nil ? .framing(unit) : opened?.framing(unit)
    }

    /// Opens a figure or closes it, or opens what is left of it without days on site.
    private mutating func toggle(_ target: Opened) {
        let next = opened == target ? nil : target
        opened = countsDaysOnSite ? next : next?.withoutRates
    }

    /// Closes the settings and goes to the present week, where every change can be read.
    private mutating func closeSettings(_ today: Day) {
        cover = nil
        day = today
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
}
