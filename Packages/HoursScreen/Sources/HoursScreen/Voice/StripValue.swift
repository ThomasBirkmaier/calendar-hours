import HoursCore

/// The strip as VoiceOver offers it: one element whose value goes to another week, month or year.
public struct StripValue: Hashable, Sendable {
    /// What the value is, such as “Week”.
    public let name: String
    /// The period on show, such as “This week, 12 to 18 October”.
    ///
    /// VoiceOver speaks it right after a step, when the strip has only set out. So it is the
    /// period that the strip goes to and not yet the one under the cursor.
    public let value: String

    /// Goes one week, one month or one year forward.
    public var next: Step { .move(1) }
    /// Goes one week, one month or one year back.
    public var previous: Step { .move(-1) }

    /// Creates the value for the state of the screen.
    public init(_ screen: Screen, _ formats: Formats) {
        let period = screen.place.period(screen.place.unit)
        name = Wording.Voice.strip(period.unit)
        value = PeriodName(period, today: screen.today, format: formats.dates).spoken
    }
}
