/// How a month can still reach the on-site goal.
public struct GoalOutlook: Hashable, Sendable {
    /// What a weekday means for the goal.
    public enum Kind: Hashable, Sendable {
        /// The day is recorded.
        case recorded(DayRecord.Attendance)
        /// The day lies ahead, or is today, and is not recorded yet.
        case open
        /// The day has passed, is no recorded day and does not count.
        case notRecorded
    }

    /// The weekdays of the month and what they mean for the goal.
    public let weekdays: [Day: Kind]
    /// The smallest number of further attendance days with which the month reaches the goal, or 0
    /// when it has reached the goal and the views show no number.
    ///
    /// It can be higher than the number of open days, because the event of a past day can still be
    /// entered.
    public let remainingDays: Int

    /// Creates the outlook, or nil when no day of the month counts.
    init?(_ weekdays: [Day: Kind], goal: OnSiteGoal) {
        let counting = weekdays.values.filter { $0 != .notRecorded }
        guard !counting.isEmpty else { return nil }
        let attended = counting.count { $0 != .open && $0 != .recorded(.atHome) }
        let tooFew = (0...counting.count)
            .prefix { AttendanceRate.percent($0, of: counting.count) < goal.percent }
        self.weekdays = weekdays
        remainingDays = max(tooFew.count - attended, 0)
    }
}
