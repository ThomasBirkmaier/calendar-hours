import Foundation

/// Adds up the time that at least one of several intervals covers.
enum CoveredTime {
    /// Returns the elapsed time that at least one of the intervals covers.
    ///
    /// Overlapping intervals count once.
    static func duration(of intervals: [DateInterval]) -> Duration {
        var covered: TimeInterval = 0
        var reached = Date.distantPast
        for interval in intervals.sorted() where interval.end > reached {
            covered += interval.end.timeIntervalSince(max(interval.start, reached))
            reached = interval.end
        }
        return .seconds(covered)
    }
}
