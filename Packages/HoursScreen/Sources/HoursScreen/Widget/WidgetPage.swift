public import HoursCore

/// What a widget shows from one entry of its schedule on.
///
/// The day is that of the entry, not that of the reading. So “This week” is the week in which
/// somebody looks at the widget. A tap opens the app wherever it lands.
public struct WidgetPage: Hashable, Sendable {
    /// The week, and in the medium widget below it the month and the year.
    ///
    /// There is none when the calendars leave every figure open or the figures no longer last.
    public let rows: [Row]
    /// Why figures are absent, or nil when nothing is wrong.
    public let note: Note?
    /// When the calendars were read, or nil as long as the figures are not old.
    ///
    /// The Lock Screen has no room for it.
    public let age: SpokenText?
    /// What VoiceOver speaks for the whole widget.
    public let spoken: String

    /// Creates the page of an entry.
    ///
    /// - Parameters:
    ///   - form: The form of the widget.
    ///   - entry: The entry whose time has come.
    ///   - facts: What was known when the widget read the calendars.
    ///   - formats: How the device writes numbers, dates and times of day.
    public init(
        _ form: Form,
        at entry: WidgetSchedule.Entry,
        _ facts: Facts,
        _ formats: Formats,
    ) {
        let later = facts.at(entry)
        let day = later.cause?.ofActualHours == nil ? entry.day : nil
        let periods = day.map(form.periods) ?? []
        rows = periods.map { Row(of: $0, in: form, later, formats) }
        note = entry.day == nil ? .outdated : later.cause.map(Note.init)
        let reading = entry.isOld && form.showsAge && day != nil ? later.reading.content : nil
        age = reading.map { Self.age(of: $0.snapshot, later, formats) }
        spoken = Wording.Voice.sentences(
            rows.flatMap(\.sentences) + [note?.text, age?.spoken].compactMap(\.self)
        )
    }
}
