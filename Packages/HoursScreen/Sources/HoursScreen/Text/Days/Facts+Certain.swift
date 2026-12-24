import HoursCore

extension Facts {
    /// Returns what the calendars say about each of some days, as soon as it is certain which of
    /// them are off.
    ///
    /// The hours of a day need only the work calendars, but what a day is needs all calendars with
    /// a role.
    func certainRecords(of days: ClosedRange<Day>) -> Slot<[DayRecord]> {
        records(of: days).flatMap { records in cause.map(Slot.withheld) ?? .known(records) }
    }
}
