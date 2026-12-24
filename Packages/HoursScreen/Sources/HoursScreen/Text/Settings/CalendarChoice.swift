public import HoursCore

/// A calendar that can have the role that is asked for.
public struct CalendarChoice: Hashable, Sendable {
    /// The identifier on this device, by which the view finds the colour of the calendar, or nil
    /// when the calendar is missing.
    public let id: CalendarID?
    /// The title of the calendar.
    public let title: String
    /// The title of its account, or nil when no other calendar has the same title.
    public let account: String?
    /// The calendar hours of an average week from Monday to Sunday, as parts of the longest day of
    /// all calendars, so that the calendar is known by its shape.
    ///
    /// It is empty where the hours say nothing about the role.
    public let week: [Double]
    /// What speaks for or against the calendar, such as “37.5 h a week”, “12 full days this year”
    /// or “missing”, or nil when nothing does.
    public let evidence: SpokenText?
    /// Whether the calendar has the role.
    public let state: ChoiceState
    /// Gives the calendar the role, or takes it away.
    public let change: SettingsChange

    /// What VoiceOver speaks, such as “Office, 37.5 hours a week”.
    ///
    /// The view adds whether the calendar is chosen.
    public var spoken: String {
        let suggested = state == .suggested ? Wording.Calendars.suggested : nil
        return [title, account, suggested, evidence?.spoken]
            .compactMap(\.self)
            .joined(separator: ", ")
    }
}
