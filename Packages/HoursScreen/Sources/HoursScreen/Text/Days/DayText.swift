import HoursCore

/// What the app says about one day.
///
/// Every place that tells of a day takes the words from here, so none calls it by another name.
struct DayText {
    /// What the day is for the attendance rate, or nil at a weekend and as long as a missing
    /// calendar could make it a day off.
    let kind: WeekColumn.Kind?
    /// Why the day is off, or nil as long as a missing calendar could give another reason.
    let dayOff: DayOffText?
    /// What stands for a day without a reason to be off and without an event.
    let noEvents: String?
    /// The work events and commutes from morning to evening.
    let events: [EventText]

    /// Creates the text for a day.
    init(_ record: DayRecord, _ facts: Facts, _ formats: Formats) {
        let isCertain = facts.cause == nil
        let reason = isCertain ? record.dayOff : nil
        kind = isCertain ? WeekColumn.Kind(record, today: facts.moment.today) : nil
        dayOff = reason.map(DayOffText.init)
        noEvents = reason == nil && record.events.isEmpty ? Wording.Days.noWork : nil
        events = record.events.map { EventText($0, on: record.day, facts.moment.clock, formats) }
    }
}
