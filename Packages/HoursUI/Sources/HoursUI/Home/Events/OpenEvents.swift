import HoursCore
import HoursScreen

/// The events of an other calendar in a period, and where they stand once they are open.
struct OpenEvents: Equatable {
    /// The calendar.
    let calendar: CalendarID
    /// The period.
    let period: Period
    /// What is said about it.
    let page: OtherCalendarPage
    /// Whether the line of the calendars is too short for the name, which then stands above the
    /// events.
    let isNamed: Bool
    /// The places of the texts at rest.
    let grid: EventGrid

    /// The name above the events, or nil when it stands in the line.
    var name: String? { isNamed ? page.name.content : nil }
}
