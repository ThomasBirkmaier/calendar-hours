public import HoursCore

/// What a widget shows from one entry of its schedule on.
///
/// The day is that of the entry, not that of the reading. So “This week” is the week in which
/// somebody looks at the widget. A tap opens the app, except on a week in the list of the large
/// one.
public struct WidgetPage: Hashable, Sendable {
    /// The week, and in the medium widget below it the month and the year, or the periods of a
    /// widget that tells of one thing.
    ///
    /// The large widget has the month and the year alone, below its weeks. There is none when the
    /// calendars leave every figure open or the figures no longer last.
    public let rows: [Row]
    /// The one figure of a small widget or of the round one of the week, or nil without a row and
    /// for a widget with several.
    public let glance: Glance?
    /// The figures of a round widget with several periods, or nil without a row and for any other
    /// one.
    public let tally: Tally?
    /// What stands on the glass of the large widget, or nil without a figure and for any other one.
    public let glass: Glass?
    /// The week on the glass of the large widget and those of the list below it, from the top to
    /// the bottom, or none as well.
    public let weeks: [Week]
    /// Why figures are absent, or nil when nothing is wrong.
    public let note: Note?
    /// When the calendars were read, or nil as long as the figures are not old.
    ///
    /// The Lock Screen has no room for it, and a small widget none beside a cause.
    public let age: SpokenText?
    /// The most important in one short text, such as “This week 37.5 / 36”, for the line above the
    /// time on the Lock Screen.
    ///
    /// While a cause withholds the target hours, it stands behind the actual ones: “37.5 h,
    /// calendar missing”.
    public let text: String
    /// The same with more words for a line that has room for them, or nil without any: the name of
    /// the week before such hours, or the role of the calendar in a cause that stands there alone.
    public let longText: String?
    /// What VoiceOver speaks for the whole widget, in the large one for the glass alone, because
    /// its weeks and its rows speak for themselves.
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
        let withheld = later.cause?.of(.targetHours).map(Note.init)
        text = shown.first?.text(beside: withheld) ?? absence.short
        longText = shown.first.map { $0.longText(beside: withheld) } ?? absence.text
        let isAged = entry.isOld && day != nil && form.showsAge(beside: words)
        glance = Glance(shown.first, in: form, showsAge: isAged, later)
        tally = Tally(shown, in: form, later, formats)
        let reading = isAged ? later.reading.content : nil
        let time = reading.map { Self.age(of: $0.snapshot, later, formats) }
        age = time
        let present = day.map { Period(.week, containing: $0) }
        let week = form == .large ? present.map { entry.chosenWeek ?? $0 } : nil
        let list = week.map { Week.all(reading: $0, later, formats) } ?? []
        let onGlass = week.map { read in
            Glass(of: read, line: list.first?.line, age: time, later, formats)
        }
        glass = onGlass
        weeks = list
        spoken = Wording.Voice.sentences(
            (onGlass?.sentences ?? shown.flatMap(\.sentences))
                + [words?.spoken, time?.spoken].compactMap(\.self)
        )
    }
}
