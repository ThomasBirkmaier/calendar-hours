/// A title that can be selected for a list.
public struct TitleChoice: Hashable, Sendable {
    /// The title as the calendar holds it.
    public let title: String
    /// What the events say about it, such as “12 times, from 7:15”, or nil when a missing calendar
    /// could say more.
    public let evidence: SpokenText?
    /// Whether it is selected.
    public let state: ChoiceState
    /// Selects the title, or clears its selection.
    public let change: SettingsChange

    /// What VoiceOver speaks, such as “Train, 12 times, from 7:15”.
    ///
    /// The view adds whether the title is selected.
    public var spoken: String {
        let suggested = state == .suggested ? Wording.Calendars.suggested : nil
        return [title, suggested, evidence?.spoken].compactMap(\.self).joined(separator: ", ")
    }
}
