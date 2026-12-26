import HoursDevice
import HoursScreen

extension Session {
    /// Does what a tap on some words asks for.
    ///
    /// - Parameters:
    ///   - tap: What the words ask for.
    ///   - open: Opens the page of the system settings with the calendar access, or the one that
    ///     says what the app stores.
    func take(_ tap: Tap, open: () -> Void) {
        guard hold.meansButton(at: now()) else { return }
        switch tap {
        case .step(let step): take(step)
        case .accessQuestion: Task { await self.askForAccess() }
        case .systemSettings, .privacyPolicy: open()
        case .deletionQuestion: asksForDeletion = true
        case .change(let change): take(change)
        case .start(let proposal): start(proposal)
        }
    }

    /// Shows the next page of the list of all calendars, unless the tap belongs to a zoom.
    func turnList() {
        guard hold.meansButton(at: now()) else { return }
        move { screen, _ in screen.turnList() }
    }

    private func askForAccess() async {
        do { try await model.requestAccess() } catch { Self.report(error) }
    }
}
