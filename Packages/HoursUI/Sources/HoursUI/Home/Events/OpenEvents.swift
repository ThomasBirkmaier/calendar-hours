import HoursCore
import HoursScreen

/// The titles of a calendar or of the work in a period, and where they stand once they are open.
struct OpenEvents: Equatable {
    /// Whose titles they are.
    let source: EventsSource
    /// What is said about the period.
    let page: OtherCalendarPage
    /// Whether the line of the calendars is too short for the name, which then stands above the
    /// titles.
    let isNamed: Bool
    /// The places of the texts at rest.
    let grid: EventGrid

    /// The name above the titles, or nil when it stands in the line.
    var name: String? { isNamed ? page.name.content : nil }
    /// The title that a tap has opened, or nil without one.
    ///
    /// The only title of a period is open by itself, so it does not count.
    var openTitle: EventTitle? {
        page.titles.content?.first { $0.isOpen && $0.step != nil }?.id
    }
}
