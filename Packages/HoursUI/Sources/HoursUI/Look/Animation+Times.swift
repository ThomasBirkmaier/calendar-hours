import SwiftUI

extension Animation {
    /// Where a way that is fast at first starts and ends, as parts of its time.
    private static let bend = (start: 0.25, end: 0.35)

    /// Returns an even change that begins and ends at some seconds.
    static func even(_ seconds: ClosedRange<Double>) -> Self {
        .linear(duration: seconds.upperBound - seconds.lowerBound).delay(seconds.lowerBound)
    }

    /// Returns a way that begins and ends at some seconds, fast at first and slow at its end.
    static func gliding(_ seconds: ClosedRange<Double>) -> Self {
        .timingCurve(
            bend.start,
            1,
            bend.end,
            1,
            duration: seconds.upperBound - seconds.lowerBound,
        )
        .delay(seconds.lowerBound)
    }
}
