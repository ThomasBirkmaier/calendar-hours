public import HoursCore

/// A title that can be selected for a list.
public struct TitleChoice: Hashable, Sendable, Identifiable {
    /// The title by which the settings know it.
    public let id: EventTitle
    /// The title in one line, or what stands for events without one.
    public let title: String
    /// What the events say about it, such as “12 times, from 07:15”, or nil when a missing calendar
    /// could say more.
    public let evidence: SpokenText?
    /// Whether it is selected.
    public let state: ChoiceState
    /// Selects the title, or clears its selection.
    public let change: SettingsChange

    /// What VoiceOver speaks, such as “Train, 12 times, from 07:15”.
    ///
    /// The view adds whether the title is selected.
    public var spoken: String {
        Wording.joined([title, state.mark, evidence?.spoken])
    }
}
