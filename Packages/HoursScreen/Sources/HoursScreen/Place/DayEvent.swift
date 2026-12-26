public import HoursCore

/// An event in the row of its day.
public struct DayEvent: Hashable, Sendable {
    /// The day.
    public let day: Day
    /// The place among the events of the day, as `EventText.id` counts them.
    let position: Int
}
