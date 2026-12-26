import HoursCore

extension TitleEvidence {
    /// Returns what the events of this year say about the title, such as “3 weekdays” or “Fri 25
    /// Dec”.
    ///
    /// Only weekdays count, as in the sentence of the settings, because the others are never off.
    /// So a holiday on a Sunday does not stand there with a date like one that is off. Only
    /// VoiceOver says that all of it is about this year, because the title needs the room.
    func words(_ formats: Formats) -> SpokenText {
        typealias Words = Wording.Titles
        guard !days.isEmpty else { return SpokenText(Wording.noneThisYear) }
        guard let first = weekdays.first else {
            return SpokenText(text: Words.noWeekday, spoken: Wording.thisYear(Words.noWeekday))
        }
        guard weekdays.count > 1 else {
            return SpokenText(
                text: formats.dates.dateWithWeekday(first),
                spoken: formats.dates.spokenWithWeekday(first),
            )
        }
        let count = Words.weekdays(formats.dates.number(weekdays.count))
        return SpokenText(text: count, spoken: Wording.thisYear(count))
    }
}
