public import HoursCore

/// What a widget shows from one entry of its schedule on.
///
/// The day is that of the entry, not that of the reading. So “This week” is the week in which
/// somebody looks at the widget. A tap opens the app wherever it lands.
public struct WidgetPage: Hashable, Sendable {
    /// The week, and in the medium widget below it the month and the year, or the month in a widget
    /// of its own.
    ///
    /// There is none when the calendars leave every figure open or the figures no longer last.
    public let rows: [Row]
    /// The one figure of a small or a round widget, or nil without a row and for the medium one.
    public let glance: Glance?
    /// Why figures are absent, or nil when nothing is wrong.
    public let note: Note?
    /// When the calendars were read, or nil as long as the figures are not old.
    ///
    /// The Lock Screen has no room for it, and a small widget none beside a cause.
    public let age: SpokenText?
    /// The most important in one short text, such as “This week 37.5 / 36”, for the line above the
    /// time on the Lock Screen.
    public let text: String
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
        let day = later.cause?.of(.actualHours) == nil ? entry.day : nil
        let shown = day.map { Row.all(in: form, around: $0, later, formats) } ?? []
        rows = shown
        let cause = entry.day == nil ? nil : later.cause
        let absence = cause.map(Note.init) ?? .outdated
        let words = entry.day == nil || cause != nil ? absence : nil
        note = words
        text = shown.first?.text ?? absence.short
        let isAged = entry.isOld && day != nil && form.showsAge(beside: words)
        glance = Glance(shown.first, in: form, showsAge: isAged, later, formats)
        let reading = isAged ? later.reading.content : nil
        age = reading.map { Self.age(of: $0.snapshot, later, formats) }
        spoken = Wording.Voice.sentences(
            rows.flatMap(\.sentences) + [note?.spoken, age?.spoken].compactMap(\.self)
        )
    }
}
