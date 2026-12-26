import Foundation
import HoursCore
import HoursDevice
import HoursScreen
import Observation

/// The settings on show and everything that the person does with them.
///
/// They are what is set. Only at the first start they are what the app proposes, and a change is
/// then an answer that nothing stores before the person confirms it.
@MainActor
@Observable
final class SettingsDesk {
    /// The settings on show.
    private(set) var shown: ShownSettings
    /// How often the person has changed something, which is felt each time.
    private(set) var changes = 0

    /// What is set, on this device and on the others.
    let store: SettingsStore

    private var memory = SettingsMemory()

    /// When the settings on show change without a change of a setting, or nil.
    ///
    /// Until then a weekly target that has been removed can come back.
    var undoEnds: Date? { memory.undoEnds }

    /// Creates the desk of an app that has just started.
    init(_ store: SettingsStore, on screen: Screen, _ facts: Facts, at time: Date) {
        self.store = store
        shown = ShownSettings(store.document, SettingsMemory(), on: screen, facts, at: time)
    }

    /// Works out what is on show after a change of the settings, the screen or the calendars.
    func show(on screen: Screen, _ facts: Facts, at time: Date) {
        shown = ShownSettings(store.document, memory, on: screen, facts, at: time)
    }

    /// Changes a setting, or notes the change as an answer to what the app proposes.
    func take(_ change: SettingsChange, at time: Date) {
        memory.keep(change, in: shown, at: time)
        if !shown.isProposal { set { try change.apply(to: &$0, at: time) } }
        changes += 1
    }

    /// Sets what the app proposes, together with all answers.
    func confirm(_ proposal: SettingsChange, at time: Date) {
        set { try proposal.apply(to: &$0, at: time) }
        // Without the settings, the answers are all that is left of what the person wants.
        if memory.isStored { memory.forgetAnswers() }
    }

    /// Deletes all settings on this device and on the others.
    ///
    /// When the device cannot store it, everything stays as it was.
    func delete(at time: Date) {
        set { $0.deleteAll(at: time) }
        if memory.isStored { forget() }
        changes += 1
    }

    /// Forgets what the app remembers beside the settings, such as a goal that was switched off.
    func forget() {
        memory = SettingsMemory()
    }

    private func set(_ edit: (inout SettingsDocument) throws -> Void) {
        do {
            try store.change(edit)
            memory.isStored = true
        } catch {
            memory.isStored = false
            Session.report(error)
        }
    }

    deinit {
        // Nothing has to be given back.
    }
}
