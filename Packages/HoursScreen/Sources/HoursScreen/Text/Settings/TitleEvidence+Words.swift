import HoursCore

extension TitleEvidence {
    /// Returns what the events say about the title, such as “12 times, from 7:15”, “3 days this
    /// year” or “Fri 25 Dec”.
    ///
    /// The time is written in the time zone of a clock.
    func words(for list: TitleList, _ clock: DayClock, _ formats: Formats) -> SpokenText {
        switch list {
        case .commute: SpokenText(times(clock, formats))
        case .sickness: SpokenText(count(weekdayCount, formats))
        case .holidays:
            if let day = days.first, days.count == 1 {
                SpokenText(
                    text: Wording.Titles.day(
                        Wording.Dates.short(day.weekday.name),
                        formats.dates.date(day),
                    ),
                    spoken: Wording.Titles.spokenDay(
                        day.weekday.name,
                        formats.dates.spoken(day),
                    ),
                )
            } else {
                SpokenText(count(days.count, formats))
            }
        }
    }

    /// Returns how often the title is used and from when as a rule.
    private func times(_ clock: DayClock, _ formats: Formats) -> String {
        typealias Words = Wording.Titles
        guard let usualStart else { return Words.noEvents }
        let count = option.count == 1 ? Words.once : Words.times(formats.dates.number(option.count))
        return Words.from(count, formats.times.time(usualStart, clock: clock))
    }

    private func count(_ days: Int, _ formats: Formats) -> String {
        switch days {
        case 0: Wording.Titles.noneThisYear
        case 1: Wording.Titles.oneDayThisYear
        default: Wording.Titles.daysThisYear(formats.dates.number(days))
        }
    }
}
