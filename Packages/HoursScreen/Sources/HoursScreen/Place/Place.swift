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
        /// The hours of each title of the work in a month or a year.
        case work(Period.Unit)
        /// The totals of all other calendars.
        case others(Period.Unit)
        /// The hours of each title of one other calendar.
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
        /// Which of the other calendars are shown.
        case others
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
    public internal(set) var day: Day {
        didSet { if Weeks.number(of: day) != Weeks.number(of: oldValue) { event = nil } }
    }
    /// Whether the rules by which the app counts are on show, above everything else.
    public internal(set) var showsRules = false
    /// Whether days on site are counted, so that there are rates, a goal and the days behind them.
    public private(set) var countsDaysOnSite: Bool

    /// What is open behind the figures, also while something lies above it, or nil at rest.
    ///
    /// No rate is open for somebody who does not use days on site. The question for the goal can
    /// be: it belongs to the settings on show, which can be ahead of the figures, and
    /// `SettingsPage` leaves it out without a commute title.
    var opened: Opened? {
        didSet {
            if opened?.calendar != oldValue?.calendar { event = nil }
            if opened?.onShow != oldValue?.onShow { title = nil }
        }
    }
    /// The title whose events are on show among those of the open calendar or of the work, or nil.
    ///
    /// It closes with its calendar, with another length of time and in the frame in which the
    /// figures turn to another period, see `Screen.closePassedTitle(at:)`. A title that is the only
    /// one of its period needs none of this, because it is always open.
    var title: OpenTitle?
    /// The event that is read in its day, where the days of the week always stand, or nil.
    ///
    /// It stays while something else opens, until the person reads another one or goes to another
    /// week, or the days show the events of another calendar.
    public internal(set) var event: DayEvent?
    private var cover: Cover?
    /// The settings while they are open in a window of their own, with one of their questions or
    /// none, or nil.
    ///
    /// They cover nothing here, so what is open stays so, and the strip keeps what it frames.
    public private(set) var beside: Open?

    /// What is open, or nil at rest.
    ///
    /// The settings lie above what was open before them, and that is open again after them.
    public var open: Open? {
        if case .settings(let question) = cover { .settings(question) } else { opened?.onShow }
    }

    /// What was open before the settings and is open again after them, or nil.
    var below: Open? { isInSettings ? opened?.onShow : nil }

    /// The day whose events are on show, above what is open, or nil.
    ///
    /// It stays while a finger closes the week, so that the events come back with a finger that
    /// turns round. `HomeFigures.shownDay` says whether they are seen.
    public var shownDay: Day? { if case .day(let day) = cover { day } else { nil } }

    /// Whether the list of all other calendars is open, or comes back once the titles of one of
    /// them close, also below the settings.
    public var hasList: Bool { opened?.hasList == true }

    /// The other calendar whose hours are open, also below the settings, or nil.
    var calendar: CalendarID? { opened?.calendar }

    /// The length of the period that the strip frames and that a step in time moves by.
    public var unit: Period.Unit { open?.unit ?? .week }

    /// Whether the settings are open, with a question or without one.
    var isInSettings: Bool { if case .settings = cover { true } else { false } }

    /// Whether the settings are open, above the figures or beside them.
    var hasSettings: Bool { isInSettings || beside != nil }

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
    /// Closes each calendar that is none of the others any more, and a list without any of them.
    ///
    /// It does so also below the settings, and the person stays in the same week, month or year.
    mutating func closeCalendars(except others: Set<CalendarID>) {
        opened = opened?.among(others)
    }

    /// Notes whether days on site are counted.
    ///
    /// When they no longer are, what is open about them closes, also the question for the goal.
    mutating func count(daysOnSite isCounted: Bool) {
        countsDaysOnSite = isCounted
        guard !isCounted else { return }
        opened = opened?.withoutRates
        close(.goal)
    }

    /// Closes a question of the settings when it is open, above the figures or beside them.
    ///
    /// The settings stay open.
    mutating func close(_ question: Question) {
        if cover == .settings(question) { cover = .settings(nil) }
        if beside == .settings(question) { beside = .settings(nil) }
    }

    /// Opens one of the questions of the settings in their own window, or closes it when it is
    /// open.
    ///
    /// Without a question it opens or closes the settings.
    mutating func tapBeside(_ question: Question?) {
        let closes = question == nil && beside != nil
        beside = closes ? nil : .settings(beside == .settings(question) ? nil : question)
    }

    /// Starts anew in the week of another day.
    ///
    /// Only the settings beside it stay.
    mutating func restart(on today: Day) {
        let last = beside
        self = Self(today: today, countsDaysOnSite: countsDaysOnSite)
        beside = last
    }
}

extension Place {
    /// Opens something, or closes it when it is open.
    ///
    /// The settings also close when one of their questions is open. The titles of an other calendar
    /// take the place of the list and lead back to it, while the list takes theirs for good. What
    /// is open for another length of time does not close, but goes over to this one.
    ///
    /// The events of a day lie as a sheet on the opened week. A tap on anything beside it only
    /// takes the sheet away, so that nobody loses the week with it.
    mutating func tap(_ target: Open, today: Day) {
        let isBesideSheet = shownDay != nil && opened == .hours(.week) && !target.isSettings
        hideDay()
        guard !isBesideSheet else { return }
        if isInSettings, !target.isSettings {
            // No figure below the settings is marked as open, so what is tapped there opens.
            closeSettings(today)
            opened = nil
        }
        if let figure = Opened(target, after: opened) {
            toggle(figure)
        } else if target == .settings(nil), isInSettings {
            closeSettings(today)
        } else if case .settings(let question) = target {
            cover = .settings(cover == .settings(question) ? nil : question)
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
    /// settings to what was open before them, from one calendar to the list of all when it came
    /// from there, and at last to rest.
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
    private mutating func toggle(_ figure: Opened) {
        let next = opened?.onShow == figure.onShow ? opened?.behind : figure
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
        case .hours(let unit), .attendance(let unit), .work(let unit), .others(let unit),
            .other(_, let unit):
            unit
        case .remaining: .month
        case .settings: .year
        }
    }
}
