import Foundation
import HoursDevice
import HoursScreen

extension Session {
    /// Changes a setting, or answers what the app proposes at the first start.
    ///
    /// The strip goes to the first week that it changes. One that belongs to no week is seen in
    /// place.
    func take(_ change: SettingsChange) {
        lead(to: change)
        desk.take(change, at: now())
        showSettings()
    }

    /// Sets what the app has proposed and closes the settings.
    func start(_ proposal: SettingsChange) {
        desk.confirm(proposal, at: now())
        take(.tap(.settings(nil)))
        showSettings()
    }

    /// Deletes all settings and closes those on show, so the screen asks for the work calendar.
    ///
    /// They also close when the device cannot store it, because the notice that says so stands
    /// outside of them.
    func deleteSettings() {
        desk.delete(at: now())
        closeSettings()
        showSettings()
    }

    /// Closes the settings with the question whether all of them are to be deleted.
    ///
    /// On a Mac, the window with the figures would otherwise go on asking.
    private func closeSettings() {
        asksForDeletion = false
        move { $0.closeSettings(at: $1) }
    }

    /// Works out anew which settings are on show, and lets the calendars be read by a proposal.
    ///
    /// Settings that a deletion has taken away close. What the app proposes would come in their
    /// place, and nobody has asked for that.
    func showSettings() {
        let isGone = desk.shown.isGone(from: desk.store.document)
        if isGone { desk.forget() }
        desk.show(on: screen, facts, at: now())
        if isGone { closeSettings() }
        let proposal = desk.shown.isProposal ? desk.shown.document : nil
        if model.proposal != proposal { model.proposal = proposal }
    }

    /// Shows the settings anew each time that they change, on this device or on another one.
    ///
    /// The model tells nothing of it as long as it reads the calendars by a proposal.
    func followStore() async {
        for await _ in Observations({ self.desk.store.document }) { showSettings() }
    }

    /// Waits until a weekly target can no longer come back, and shows so.
    func waitForUndo() async {
        guard let end = desk.undoEnds else { return }
        let seconds = max(end.timeIntervalSince(now()), 0)
        guard (try? await Task.sleep(for: .seconds(seconds))) != nil else { return }
        showSettings()
    }

    /// Takes over what other devices set, until the task is cancelled.
    func followSettings() async {
        do { try await desk.store.follow() } catch { Self.report(error) }
    }

    /// Gives other devices what has been set here, and takes over what they have set.
    func exchangeSettings() {
        do { try desk.store.exchange() } catch { Self.report(error) }
    }
}
