public import Foundation
import HoursCore

/// What the app remembers of the settings while it runs, beside what is set.
///
/// Nothing of it is stored, and no other device knows it.
public struct SettingsMemory: Hashable, Sendable {
    /// How long a weekly target can come back after its removal, in seconds.
    private static let undoTime = 5.0

    /// Whether the device has kept the last change of a setting.
    public var isStored = true
    /// What the person has changed in a proposal, in this order.
    private(set) var answers: [SettingsChange] = []
    /// The weekly target that has been removed last, or nil.
    private var removed: TargetChange?
    /// When this offer ends, or nil without one.
    ///
    /// The settings on show then change without a change of a setting.
    public private(set) var undoEnds: Date?
    /// The last on-site goal that has been switched off, or nil.
    private(set) var goal: OnSiteGoal?

    /// Creates the memory of an app that has just started.
    public init() {}

    /// Remembers what a change takes away, and in a proposal the change itself.
    ///
    /// - Parameters:
    ///   - change: What the person asks for.
    ///   - shown: The settings on show, before the change.
    ///   - time: When the person asks for it.
    public mutating func keep(_ change: SettingsChange, in shown: ShownSettings, at time: Date) {
        if shown.isProposal { answers.append(change) }
        switch change {
        case .target(let removal) where removal.target == nil:
            let target = shown.document.weeklyTargets.byStartMonth[removal.month]
            removed = TargetChange(target: target, month: removal.month)
            undoEnds = time + Self.undoTime
        case .goal(nil): goal = shown.document.onSiteGoal
        default: break
        }
    }

    /// Returns what brings the weekly target back that has just been removed, or nil when it is too
    /// late or its month has a target again.
    func undo(for settings: SettingsDocument, at time: Date) -> TargetChange? {
        guard let removed, let undoEnds, time < undoEnds else { return nil }
        return settings.weeklyTargets.byStartMonth[removed.month] == nil ? removed : nil
    }

    /// Forgets what the person has changed in a proposal, once it is confirmed.
    public mutating func forgetAnswers() {
        answers = []
    }
}
