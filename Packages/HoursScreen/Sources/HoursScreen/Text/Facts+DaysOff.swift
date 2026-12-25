import HoursCore

extension Facts {
    /// Returns whether a period is off as a whole: each of its weekdays is a day off, and nobody
    /// worked in it.
    func isOff(_ period: Period) -> Bool {
        guard let summary = summary(of: period).content, summary.actual == .zero,
            summary.target ?? .zero == .zero,
            let records = certainRecords(of: period.days).content
        else { return false }
        return records.allSatisfy { !$0.day.weekday.isWorkingDay || $0.dayOff != nil }
    }
}
