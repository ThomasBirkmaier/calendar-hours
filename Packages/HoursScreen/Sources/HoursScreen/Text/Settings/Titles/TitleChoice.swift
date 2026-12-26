public import HoursCore

/// A title that can be selected for a list.
public struct TitleChoice: Hashable, Sendable, Identifiable {
    /// The title by which the settings know it.
    public let id: EventTitle
    /// The title in one line, or what stands for events without one.
    public let title: String
    /// What the events say about it, such as “3 weekdays”, or nil when a missing calendar could
    /// say more.
    public let evidence: SpokenText?
    /// Whether it is selected.
    public let isChosen: Bool
    /// Selects the title, or clears its selection.
    public let change: SettingsChange

    /// What VoiceOver speaks, such as “Sick, 3 weekdays this year”.
    ///
    /// The view adds whether the title is selected.
    public var spoken: String {
        Wording.joined([title, evidence?.spoken])
    }
}
