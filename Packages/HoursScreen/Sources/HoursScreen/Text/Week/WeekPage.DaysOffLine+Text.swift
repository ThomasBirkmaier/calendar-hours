import HoursCore

extension WeekPage.DaysOffLine {
    /// The reasons as one text, such as “Vacation, Good Friday” or “Vacation +1”.
    var text: String {
        let titles = Wording.joined(daysOff.map(\.reason.title))
        return rest.map { "\(titles) \($0.text)" } ?? titles
    }

    /// Returns why days of a week are off, in ever shorter lines, or nothing without a day off and
    /// as long as nobody knows it.
    ///
    /// Unlike the note of the week they are there beside a cause that leaves them certain.
    static func all(in week: Period, _ facts: Facts, _ formats: Formats) -> [Self] {
        let records = facts.records(of: week.days, for: .targetHours).content ?? []
        let daysOff = WeekPage.DaysOff.byReason(in: records)
        return daysOff.isEmpty ? [] : all(daysOff, formats)
    }
}
