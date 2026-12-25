import HoursCore
import Testing

/// The events of the week from 11 to 17 January 2027, and the figures that are right for it.
///
/// The weekly target is 40 h.
struct CommuteWeek: CustomTestStringConvertible, Sendable {
    /// What a week shows, and what its recorded days are.
    struct Figures: Hashable, Sendable {
        var actual: String?
        var target: String? = "40"
        var withCommute: String?
        var onSite: [Day] = []
        var atHome: [Day] = []
        var off: [Day] = []
        var rate: String?
    }

    let testDescription: String
    let figures: Figures
    /// Adds the events to calendars that have the roles of their names.
    let fill: @Sendable (inout Scenario) -> Void
}
