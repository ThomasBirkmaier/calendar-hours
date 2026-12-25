public import Foundation

extension DayClock {
    private static let secondsInDay: TimeInterval = 86_400

    /// Returns the seconds from midnight to the time that a clock on the wall shows at a moment.
    ///
    /// Unlike the time since the day began, it is the same on days on which the clocks change.
    public func timeOfDay(at moment: Date) -> TimeInterval {
        let offset = TimeInterval(timeZone.secondsFromGMT(for: moment))
        let seconds = (moment.timeIntervalSinceReferenceDate + offset)
            .truncatingRemainder(dividingBy: Self.secondsInDay)
        return seconds < 0 ? seconds + Self.secondsInDay : seconds
    }
}
