public import HoursCore

/// The settings that the screen shows.
///
/// They are what is set. Only at the first start, when no calendar has a role and the settings are
/// open, they are what the app proposes.
public struct ShownSettings: Sendable {
    /// What is shown.
    ///
    /// The figures belong to a reading by these settings, so the person sees at once what an answer
    /// does.
    public let document: SettingsDocument
    /// What the app proposes, or nil when what is shown is set.
    let proposal: Proposal?
    /// Whether the device has kept the last change of a setting.
    let isStored: Bool

    /// Whether nobody has confirmed yet what is shown.
    ///
    /// A change is then only an answer, which the app keeps until the confirmation and forgets when
    /// it is quit.
    public var isProposal: Bool { proposal != nil }

    /// Creates the settings for a screen.
    ///
    /// - Parameters:
    ///   - document: What is set.
    ///   - isStored: Whether the device has kept the last change of it.
    ///   - answers: What the person has changed in a proposal, in this order.
    ///   - screen: Where the person is.
    ///   - facts: What is known, by whatever settings.
    public init(
        _ document: SettingsDocument,
        isStored: Bool,
        answers: [SettingsChange],
        on screen: Screen,
        _ facts: Facts,
    ) {
        let isOpen = screen.place.open?.isSettings == true
        proposal = isOpen ? Proposal(answers, document, facts) : nil
        self.document = proposal?.settings ?? document
        self.isStored = isStored
    }
}
