import HoursCore

extension DateFormat {
    /// Returns a date with its weekday, such as “Mon 12 Oct” or “Mon Oct 12”.
    func dateWithWeekday(_ day: Day) -> String {
        Wording.Days.date(day.weekday.shortName, date(day))
    }

    /// Returns a date with its weekday as VoiceOver speaks it, such as “Monday, 12 October”.
    func spokenWithWeekday(_ day: Day) -> String {
        Wording.Days.spokenDate(day.weekday.name, spoken(day))
    }
}
