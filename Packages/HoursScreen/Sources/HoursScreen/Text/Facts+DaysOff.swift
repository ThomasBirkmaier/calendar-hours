import HoursCore

extension Facts {
    /// Returns whether a period is off as a whole: each of its weekdays is a day off, and nobody
    /// worked in it.
    func isOff(_ period: Period) -> Bool { isOff(on: period.days) }

    /// Returns whether some days are off as a whole, which those of a weekend alone are not.
    func isOff(on days: ClosedRange<Day>) -> Bool {
        guard let records = records(of: days, for: .targetHours).content else { return false }
        let weekdays = records.filter(\.day.weekday.isWorkingDay)
        return !weekdays.isEmpty && weekdays.allSatisfy { $0.dayOff != nil }
            && records.allSatisfy { $0.actual == .zero }
    }
}
