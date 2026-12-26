public import HoursCore

/// A calendar that can have the role that is asked for, or the choice of none, or an other calendar
/// that can be shown.
public struct CalendarChoice: Hashable, Sendable, Identifiable {
    /// What tells the calendar from all others.
    public enum Identity: Hashable, Sendable {
        /// The identifier on this device, by which the view finds the colour of the calendar.
        case device(CalendarID)
        /// The description by which the settings know a calendar that is missing.
        case missing(CalendarDescription)
        /// No calendar at all, so the view draws neither a dot nor a ring.
        case noCalendar
    }

    /// How high the bars of an average week can get, in points.
    public static let heightOfWeek = Design.Choices.week

    /// What tells the calendar from all others.
    public let id: Identity
    /// The name of the calendar as the device has it, or “None”.
    public let name: String
    /// The name of its account, or nil when no other calendar has the same name.
    public let account: String?
    /// The bars of an average week from Monday to Sunday, as parts of the height that one can have,
    /// so that the calendar is known by its shape.
    ///
    /// An hour is as high in every calendar. It is empty without hours and where they say nothing
    /// about the role.
    public let week: [Double]
    /// What there is to say about the calendar, such as “37.5 h”, “12 full days”, “none this year”
    /// or “missing”, or nil for nothing.
    public let evidence: SpokenText?
    /// Whether the calendar has the role, or whether none has it.
    ///
    /// An other calendar is chosen as long as it is not left out.
    /// It is never a suggestion: what the app finds at the first start is chosen already, and later
    /// on the person has decided.
    public let state: ChoiceState
    /// Gives the calendar the role or takes it away, and for “None” takes it away from all.
    ///
    /// An other calendar is left out or shown again.
    public let change: SettingsChange

    /// What VoiceOver speaks, such as “Office, 37.5 hours a week”.
    ///
    /// The view adds whether the calendar is chosen.
    public var spoken: String {
        Wording.joined([name, account, evidence?.spoken])
    }
}
