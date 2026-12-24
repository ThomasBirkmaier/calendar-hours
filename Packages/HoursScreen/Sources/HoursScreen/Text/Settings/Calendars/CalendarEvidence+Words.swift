import HoursCore

extension CalendarEvidence {
    /// Returns what speaks for a role, such as “37.5 h a week”, or nil when nothing does.
    ///
    /// Work is known by its hours, and days off by all-day events.
    func words(for role: CalendarRole, _ formats: Formats) -> SpokenText? {
        typealias Words = Wording.Calendars
        guard role == .work else {
            return switch fullDays {
            case 0: nil
            case 1: SpokenText(Words.oneFullDay)
            default: SpokenText(Words.fullDays(formats.dates.number(fullDays)))
            }
        }
        guard hours > .zero else { return nil }
        let number = formats.hours.hours(hours)
        return SpokenText(
            text: Words.hoursAWeek(Wording.Targets.hours(number)),
            spoken: Words.hoursAWeek(formats.spoken(hours: number)),
        )
    }
}
