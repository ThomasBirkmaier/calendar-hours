import HoursCore

extension DateFormat {
    /// Returns the first day of a week in a list, such as “28”, or “5 Oct” for the first week that
    /// begins in its month.
    func inList(_ week: Period) -> String {
        let first = week.days.lowerBound
        let isFirst = first.numberInMonth <= Weekday.allCases.count
        return isFirst ? date(first) : number(first.numberInMonth)
    }

    /// Returns a date with its weekday, such as “Mon 12 Oct” or “Mon Oct 12”.
    func dateWithWeekday(_ day: Day) -> String {
        Wording.Dates.date(day.weekday.shortName, date(day))
    }

    /// Returns a date with its weekday as VoiceOver speaks it, such as “Monday, 12 October”.
    func spokenWithWeekday(_ day: Day) -> String {
        Wording.joined([day.weekday.name, spoken(day)])
    }

    /// Returns a month with its year, such as “July 2026”.
    func monthAndYear(_ month: Month) -> String {
        Wording.Dates.month(month.name, number(month.year))
    }

    /// Returns a month with its year as short as possible, such as “Jul 2026”.
    func shortMonthAndYear(_ month: Month) -> String {
        Wording.Dates.month(month.shortName, number(month.year))
    }
}
