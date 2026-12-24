/// The share of the attendance days in the recorded days.
public struct AttendanceRate: Hashable, Sendable {
    private static let percentOfAll = 100

    /// The number of days on site and days off.
    public let attendanceDays: Int
    /// The number of recorded days, at least 1.
    public let recordedDays: Int

    /// The share in whole percent, a half rounded up.
    public var percent: Int {
        Self.percent(attendanceDays, of: recordedDays)
    }

    /// Creates the rate, or nil when there is no recorded day.
    init?(of days: [DayRecord.Attendance]) {
        guard !days.isEmpty else { return nil }
        attendanceDays = days.count { $0 != .atHome }
        recordedDays = days.count
    }

    /// Returns the share of some days in at least one day, in whole percent, a half rounded up.
    static func percent(_ part: Int, of all: Int) -> Int {
        Int((Double(percentOfAll * part) / Double(all)).rounded())
    }
}
