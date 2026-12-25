import HoursCore

extension TitleEvidence {
    /// Returns what the events of this year say about the title, such as “12 times, from 07:15”,
    /// “3 weekdays” or “Fri 25 Dec”.
    ///
    /// The time is written in the time zone of a clock. All of it is about this year, which only
    /// VoiceOver says, because the title needs the room.
    func words(for list: TitleList, _ clock: DayClock, _ formats: Formats) -> SpokenText {
        list == .commute ? times(clock, formats) : wholeDays(formats)
    }

    /// Returns how often the title is used and from when as a rule.
    private func times(_ clock: DayClock, _ formats: Formats) -> SpokenText {
        typealias Words = Wording.Titles
        guard let usualStart else { return SpokenText(Words.noneThisYear) }
        let count = timedCount == 1 ? Words.once : Words.times(formats.dates.number(timedCount))
        let start = formats.times.time(usualStart, clock: clock)
        return SpokenText(
            text: Words.from(count, start),
            spoken: Words.from(Wording.thisYear(count), start),
        )
    }

    /// Returns the only day, or how many weekdays there are.
    ///
    /// Only weekdays count, as in the sentence of the settings, because the others are never off.
    private func wholeDays(_ formats: Formats) -> SpokenText {
        typealias Words = Wording.Titles
        guard let first = days.first else { return SpokenText(Words.noneThisYear) }
        guard days.count > 1 else {
            return SpokenText(
                text: formats.dates.dateWithWeekday(first),
                spoken: formats.dates.spokenWithWeekday(first),
            )
        }
        let count =
            weekdayCount == 0 ? Words.noWeekday : formats.count(weekdayCount, Words.weekdays)
        return SpokenText(text: count, spoken: Wording.thisYear(count))
    }
}
