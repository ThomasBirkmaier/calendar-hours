/// What a weekday means for the attendance rate and the on-site goal.
public enum DayKind: Hashable, Sendable {
    /// The day is recorded.
    case recorded(DayRecord.Attendance)
    /// The day lies ahead, or is today, and is not recorded yet.
    case open
    /// The day has passed, is no recorded day and does not count.
    case notRecorded

    /// Creates the kind of a day, or nil at a weekend.
    public init?(_ record: DayRecord, today: Day) {
        guard record.day.weekday.isWorkingDay else { return nil }
        self =
            record.attendance.map(Self.recorded) ?? (record.day < today ? .notRecorded : .open)
    }
}
