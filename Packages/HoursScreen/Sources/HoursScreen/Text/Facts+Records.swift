import HoursCore

extension Facts {
    /// Returns what the calendars say about each of some days.
    ///
    /// Without all work calendars they say nothing about any day.
    func records(of days: ClosedRange<Day>) -> Slot<[DayRecord]> {
        records(of: days, withheldBy: cause?.ofActualHours)
    }

    /// Returns what the calendars say about each of some days, as soon as it is certain which of
    /// them are off.
    ///
    /// The hours of a day need only the work calendars, but what a day is needs all calendars with
    /// a role.
    func certainRecords(of days: ClosedRange<Day>) -> Slot<[DayRecord]> {
        records(of: days, withheldBy: cause)
    }

    /// Returns whether a period is off as a whole: each of its weekdays is a day off, and nobody
    /// worked in it.
    func isOff(_ period: Period) -> Bool {
        guard let summary = summary(of: period).content, summary.actual == .zero,
            summary.target ?? .zero == .zero,
            let records = certainRecords(of: period.days).content
        else { return false }
        return records.allSatisfy { !$0.day.weekday.isWorkingDay || $0.dayOff != nil }
    }

    /// Returns what a day is for the attendance rate, or nil at a weekend and for somebody who does
    /// not use days on site.
    ///
    /// Without them a record says nothing about it, which must not be taken for a day without one.
    func kind(of record: DayRecord) -> DayKind? {
        countsDaysOnSite ? DayKind(record, today: moment.today) : nil
    }

    /// Returns the records of some days.
    ///
    /// Days that have not been read are on their way, whatever a cause withholds then.
    private func records(
        of days: ClosedRange<Day>,
        withheldBy cause: Cause?,
    ) -> Slot<[DayRecord]> {
        evaluation.flatMap { evaluation in
            guard evaluation.covers(days) else { return .waiting }
            return cause.map(Slot.withheld) ?? .known(days.compactMap(evaluation.record))
        }
    }
}
