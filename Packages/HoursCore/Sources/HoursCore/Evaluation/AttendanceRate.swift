/// The share of the days on site in all days that count.
public struct AttendanceRate: Hashable, Sendable {
    private static let percentOfAll = 100

    /// The number of days on site, days off included.
    public let onSiteDays: Int
    /// The number of all days that count, at least 1.
    public let recordedDays: Int

    /// The share in whole percent, a half rounded up.
    public var percent: Int {
        Int((Double(Self.percentOfAll * onSiteDays) / Double(recordedDays)).rounded())
    }

    /// Creates the rate, or nil when no day counts.
    init?(of days: some Sequence<DayRecord.Attendance>) {
        var onSite = 0
        var recorded = 0
        for day in days {
            recorded += 1
            if day == .onSite { onSite += 1 }
        }
        guard recorded > 0 else { return nil }
        onSiteDays = onSite
        recordedDays = recorded
    }
}
