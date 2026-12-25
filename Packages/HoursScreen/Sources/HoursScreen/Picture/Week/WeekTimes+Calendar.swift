import HoursCore

extension WeekTimes {
    /// Creates the week of a calendar that has the rows in place of the work, or nil as long as
    /// its days have not been read.
    init?(_ week: Period, of calendar: CalendarID, _ facts: Facts, _ formats: Formats) {
        let days = week.days.compactMap { day in
            facts.events(of: calendar, on: day).content
                .map { events in
                    let hours = facts.hours(of: calendar, on: day...day).content ?? .zero
                    return DayTimes(day, events, hours / .hours(1), facts.moment.clock, formats)
                }
        }
        let known = facts.snapshot.content?.calendars.first { $0.id == calendar }
        self.init(days, of: known?.description.name)
    }

    /// Creates a week of whose work a cause says nothing, or nil as long as its days have not been
    /// read.
    ///
    /// Where the days always stand, they do so without it.
    init?(unknown week: Period, _ facts: Facts, _ formats: Formats) {
        guard facts.evaluation.content?.covers(week.days) == true else { return nil }
        let days = week.days.map { DayTimes($0, [], 0, facts.moment.clock, formats) }
        self.init(days, of: nil)
    }

    private init?(_ days: [DayTimes], of calendar: String?) {
        guard days.count == Weekday.allCases.count else { return nil }
        self.days = days
        self.calendar = calendar
        column = WeekColumn(target: nil, days: days.map(\.entry), isInOrder: true)
        workingDay = Design.DayLine.day
        isEmpty = false
    }
}
