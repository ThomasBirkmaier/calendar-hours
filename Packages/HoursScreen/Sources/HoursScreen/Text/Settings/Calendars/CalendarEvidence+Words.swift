import HoursCore

extension CalendarEvidence {
    /// How high the bars of an average week are, or nothing without an hour.
    var week: [Double] {
        guard hours > .zero else { return [] }
        let hour = Design.Choices.hour / Design.Choices.week
        return hoursOfDays.map { min($0 / .hours(1) * hour, 1) }
    }

    /// Returns what speaks for a role, such as “37.5 h” or “24 full days”, or nil for nothing.
    ///
    /// Work and commutes are known by their hours, and days off by all-day events. Only VoiceOver
    /// says that the hours are those of a week and the days those of this year: what is seen stands
    /// beside a week of bars, and the name of the calendar needs the room.
    func words(for role: CalendarRole, _ formats: Formats) -> SpokenText? {
        typealias Words = Wording.Calendars
        guard role.isTimed else {
            guard fullDays > 0 else { return nil }
            let count = formats.count(fullDays, Words.fullDays)
            return SpokenText(text: count, spoken: Wording.thisYear(count))
        }
        guard hours > .zero else { return nil }
        let number = formats.hours.hours(hours)
        return SpokenText(
            text: Wording.Targets.hours(number),
            spoken: Words.hoursAWeek(formats.spoken(hours: number)),
        )
    }
}
