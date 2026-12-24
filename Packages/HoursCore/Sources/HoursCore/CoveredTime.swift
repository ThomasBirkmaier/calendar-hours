public import Foundation

/// Adds up the time that at least one of several intervals covers.
public enum CoveredTime {
    /// Returns the elapsed time inside `bounds` that at least one of `intervals` covers.
    ///
    /// Overlapping intervals count once. An interval that reaches over an edge of `bounds` counts
    /// only with its part inside.
    ///
    /// - Parameters:
    ///   - intervals: The intervals, in any order.
    ///   - bounds: The period whose covered time is wanted.
    /// - Returns: The covered time in seconds, at least 0 and at most the duration of `bounds`.
    public static func seconds(
        of intervals: some Sequence<DateInterval>,
        in bounds: DateInterval,
    ) -> TimeInterval {
        var covered: TimeInterval = 0
        var reached = bounds.start
        for interval in intervals.sorted() {
            let start = max(interval.start, reached)
            let end = min(interval.end, bounds.end)
            guard start < end else { continue }
            covered += end.timeIntervalSince(start)
            reached = end
        }
        return covered
    }
}
