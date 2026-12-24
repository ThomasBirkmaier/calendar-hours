import HoursCore

extension DateFormat {
    /// Returns a month with its year, such as “July 2026”.
    func monthAndYear(_ month: Month) -> String {
        Wording.Targets.month(month.name, number(month.year))
    }

    /// Returns a month with its year as short as possible, such as “Jul 2026”.
    func shortMonthAndYear(_ month: Month) -> String {
        Wording.Targets.month(month.shortName, number(month.year))
    }
}
