import HoursCore

/// The title whose events are on show, with the period among whose titles it has been opened.
struct OpenTitle: Hashable {
    let title: EventTitle
    let period: Period
}
