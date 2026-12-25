import HoursCore

extension Facts {
    /// Returns whether a period is off as a whole: each of its weekdays is a day off, and nobody
    /// worked in it.
    func isOff(_ period: Period) -> Bool {
        guard summary(of: period).content?.actual == .zero,
            let records = records(of: period.days, for: .targetHours).content
        else { return false }
        return records.allSatisfy { !$0.day.weekday.isWorkingDay || $0.dayOff != nil }
    }
}
