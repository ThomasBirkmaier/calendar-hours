/// The share of the attendance days in the recorded days.
public struct AttendanceRate: Hashable, Sendable {
    private static let percentOfAll = 100

    /// The number of days on site and days off.
    public let attendanceDays: Int
    /// The number of recorded days, at least 1.
    public let recordedDays: Int

    /// The share in whole percent, a half rounded up.
    public var percent: Int {
        Int((Double(Self.percentOfAll * attendanceDays) / Double(recordedDays)).rounded())
    }

    /// Creates the rate, or nil when there is no recorded day.
    init?(of days: [DayRecord.Attendance]) {
        guard !days.isEmpty else { return nil }
        attendanceDays = days.count { $0 != .atHome }
        recordedDays = days.count
    }
}
