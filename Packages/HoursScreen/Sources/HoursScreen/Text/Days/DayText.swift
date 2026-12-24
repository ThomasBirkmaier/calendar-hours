import HoursCore

/// What the app says about one day.
///
/// Every place that tells of a day takes the words from here, so none calls it by another name.
struct DayText {
    /// What the day is for the attendance rate, or nil at a weekend, for somebody who does not use
    /// days on site and as long as a missing calendar could make it a day off.
    let kind: DayKind?
    /// Why the day is off, or nil as long as a missing calendar could give another reason.
    let dayOff: DayOffText?
    /// What stands for a day without a reason to be off and without an event.
    let noEvents: String?

    /// Creates the text for a day.
    init(_ record: DayRecord, _ facts: Facts) {
        let isCertain = facts.cause == nil
        let reason = isCertain ? record.dayOff : nil
        kind = isCertain ? facts.kind(of: record) : nil
        dayOff = reason.map(DayOffText.init)
        noEvents = reason == nil && record.events.isEmpty ? facts.noWork : nil
    }
}
