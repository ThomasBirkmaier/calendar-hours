import Foundation
import HoursCore

/// One question for the events of a range of days that EventKit answers in full.
struct EventQuery {
    /// The days of four years without a leap day.
    ///
    /// EventKit leaves out what lies more than four years after the start of a question.
    private static let longestRange = 1_460

    /// The time that the question covers.
    let interval: DateInterval
    /// Whether the question also stands for the events that started before it.
    private let isFirst: Bool

    /// Returns the questions that together cover a range of days.
    static func queries(for days: ClosedRange<Day>, clock: DayClock) -> [Self] {
        stride(from: days.lowerBound, through: days.upperBound, by: longestRange)
            .map { first in
                let last = min(first.advanced(by: longestRange - 1), days.upperBound)
                let start = clock.start(of: first)
                let end = clock.start(of: last.advanced(by: 1))
                return Self(
                    interval: DateInterval(start: start, end: max(start, end)),
                    isFirst: first == days.lowerBound,
                )
            }
    }

    /// Returns whether an event from the answer belongs to this question.
    ///
    /// An event that reaches from one question into the next is in both answers, but belongs only
    /// to the one in which it starts.
    func owns(eventFrom start: Date) -> Bool {
        isFirst || start >= interval.start
    }
}
