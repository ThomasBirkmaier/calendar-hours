import HoursCore

/// The word for the work in front of the other calendars, which opens and closes its titles.
///
/// It is none of these calendars, so nothing that counts or lists them knows it. It says no hours,
/// because those of the period stand in the row above.
public struct WorkEntry: Hashable, Sendable {
    /// The word.
    public let text: String
    /// What VoiceOver speaks, such as “Work, October”.
    public let spoken: String
    /// What a tap does.
    public let step: Step
    /// Whether the titles of the work are open.
    public let isOpen: Bool

    /// Creates the word, or nil as long as no hours of a month or a year are open to which the
    /// titles belong.
    ///
    /// - Parameters:
    ///   - open: What is open.
    ///   - name: The name of the period of the calendars beside it.
    init?(beside open: Place.Open?, in name: PeriodName) {
        let unit = name.period.unit
        switch open {
        case .hours, .work, .other: break
        case .attendance, .remaining, .others, .settings, nil: return nil
        }
        guard unit != .week else { return nil }
        text = Wording.Calendars.kind(of: .work)
        spoken = Wording.joined([text, name.spoken])
        step = .tap(.work(unit))
        isOpen = open == .work(unit)
    }
}
