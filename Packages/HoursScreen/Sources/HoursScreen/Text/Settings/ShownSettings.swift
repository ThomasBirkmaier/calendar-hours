public import Foundation
public import HoursCore

/// The settings that the screen shows.
///
/// They are what is set. Only at the first start, when no calendar has ever got a role, or none
/// since all settings were deleted, and the settings are open, they are what the app proposes.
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
    /// What brings the weekly target back that has just been removed, or nil.
    public let undo: TargetChange?
    /// The goal that comes back when the person switches it on, or nil when there was none.
    let lastGoal: OnSiteGoal?

    /// Whether nobody has confirmed yet what is shown.
    ///
    /// A change is then only an answer, which the app keeps until the confirmation and forgets when
    /// it is quit.
    public var isProposal: Bool { proposal != nil }

    /// Creates the settings for a screen.
    ///
    /// - Parameters:
    ///   - document: What is set.
    ///   - memory: What the app remembers beside it.
    ///   - screen: Where the person is.
    ///   - facts: What is known, by whatever settings.
    ///   - time: When the settings are seen.
    public init(
        _ document: SettingsDocument,
        _ memory: SettingsMemory,
        on screen: Screen,
        _ facts: Facts,
        at time: Date,
    ) {
        let isOpen = screen.place.isInSettings
        proposal = isOpen ? Proposal(memory.answers, document, facts) : nil
        let shown = proposal?.settings ?? document
        self.document = shown
        isStored = memory.isStored
        lastGoal = memory.goal
        undo = memory.undo(for: shown, at: time)
    }

    /// Returns whether a deletion has taken away the calendars with a role that are shown here.
    ///
    /// What the app proposes at the first start stays, because it is not set yet.
    ///
    /// - Parameter settings: What is set now.
    /// - Returns: Whether the open settings have to close.
    public func isGone(from settings: SettingsDocument) -> Bool {
        !isProposal && !document.decidedCalendars.isEmpty && settings.decidedCalendars.isEmpty
    }
}
