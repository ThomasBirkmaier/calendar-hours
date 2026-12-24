public import Foundation

/// A timed event that a number is made of.
public struct CountedEvent: Hashable, Sendable {
    /// The title of the event.
    public let title: EventTitle
    /// When the event starts and ends, also where it reaches beyond the day or period in question.
    public let time: DateInterval
    /// Whether the event is a commute, which has no part in the actual hours.
    public let isCommute: Bool
}

extension CountedEvent: Comparable {
    /// Orders events by their start, then by their end, then by their title.
    public static func < (left: Self, right: Self) -> Bool {
        left.time == right.time ? left.title.text < right.title.text : left.time < right.time
    }
}
