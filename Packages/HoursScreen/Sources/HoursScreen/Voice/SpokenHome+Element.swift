public import HoursCore

extension SpokenHome {
    /// What VoiceOver stops at.
    public struct Element: Hashable, Sendable {
        /// What it speaks.
        public let spoken: String
        /// What a tap does, or nil when there is nothing to tap.
        public let tap: Tap?
        /// Whether what a tap opens is there, or nil when a tap opens nothing here.
        public let disclosure: Disclosure?
        /// What it tells of, whatever a tap on it does, or nil for all but the figures.
        ///
        /// One without it and without a tap belongs to the one before it.
        public private(set) var subject: Subject?
    }
}

extension SpokenHome.Element {
    /// The two states of something that a tap opens and closes.
    public enum Disclosure: Sendable {
        /// It is there, and a tap closes it.
        case open
        /// It is not there, and a tap opens it.
        case closed

        /// What VoiceOver speaks for it: “Open” or “Closed”.
        public var words: String {
            switch self {
            case .open: Wording.Voice.open
            case .closed: Wording.Voice.closed
            }
        }

        /// Creates the state.
        init(isOpen: Bool) {
            self = isOpen ? .open : .closed
        }
    }

    /// What the figures above the strip tell of.
    public enum Subject: Hashable, Sendable {
        /// The hours of a period of a length.
        case hours(Period.Unit)
        /// Its days on site.
        case onSite(Period.Unit)
        /// A day of the week.
        case day(Day)
        /// What the signs of the days on the strip mean.
        case dayKey
    }

    /// Creates words with nothing to tap.
    init(_ spoken: String) {
        self.init(spoken: spoken, tap: nil, disclosure: nil)
    }

    /// Creates words that can be tapped.
    init(_ button: TapText) {
        self.init(spoken: button.spoken, tap: button.tap, disclosure: nil)
    }

    /// Creates something that a step opens and closes.
    init(_ spoken: String, _ step: Step, isOpen: Bool) {
        self.init(
            spoken: spoken,
            tap: .step(step),
            disclosure: Disclosure(isOpen: isOpen),
        )
    }

    /// Creates the hours of a period, or nil when nothing can be said about them.
    init?(_ hours: HoursFigure) {
        guard hours.actual.hasAnswer else { return nil }
        if hours.isButton {
            self.init(hours.spoken, hours.step, isOpen: hours.isOpen)
        } else {
            self.init(hours.spoken)
        }
        subject = .hours(hours.unit)
    }

    /// Creates the attendance rate of a period, or nil when nothing can be said about it.
    init?(_ rate: RateFigure) {
        guard rate.percent.hasAnswer else { return nil }
        self.init(rate.spoken, rate.step, isOpen: rate.isOpen)
        subject = .onSite(rate.unit)
    }

    /// Creates the days that a rate is made of, or nil when nothing can be said about them.
    init?(_ split: RateSplit) {
        guard split.text.hasAnswer else { return nil }
        self.init(split.spoken)
    }

    /// Creates what the signs of the days on the strip mean, or nil while nobody knows how many
    /// there are.
    init?(_ key: DayKey) {
        let counts = key.entries.compactMap { entry in
            entry.count.content.map { Wording.Days.count($0, entry.name) }
        }
        guard counts.count == key.entries.count else { return nil }
        self.init(Wording.sentence(key.name.spoken, counts))
        subject = .dayKey
    }

    /// Creates a day of the opened week.
    init(_ day: DayRow) {
        self.init(day.spoken, day.step, isOpen: day.isOpen)
        subject = .day(day.id)
    }

    /// Creates a day of the week where the days always stand: a tap reads its next event there, and
    /// one without an event has nothing to tap.
    init(standing day: DayRow) {
        if case .nextEvent = day.step {
            self.init(spoken: day.spoken, tap: .step(day.step), disclosure: nil)
        } else {
            self.init(day.spoken)
        }
        subject = .day(day.id)
    }

    /// Creates a day behind an attendance rate.
    init(_ day: AttendanceDay) {
        self.init(spoken: day.spoken, tap: .step(day.step), disclosure: nil)
    }

    /// Creates a week or a month on the strip.
    init(_ part: PeriodPart) {
        self.init(spoken: part.spoken, tap: .step(part.step), disclosure: nil)
    }

    /// Creates the hours of an other calendar.
    init(_ calendar: OtherCalendarFigure) {
        self.init(calendar.spoken, calendar.step, isOpen: calendar.isOpen)
    }

    /// Creates the word that opens the titles of the work.
    init(_ work: WorkEntry) {
        self.init(work.spoken, work.step, isOpen: work.isOpen)
    }

    /// Creates a title with its hours, which is a text when it is the only one and always open.
    init(_ title: TitleRow) {
        if let step = title.step {
            self.init(title.spoken, step, isOpen: title.isOpen)
        } else {
            self.init(title.spoken)
        }
    }
}
