import HoursDevice
import HoursScreen

extension Session {
    /// Does what a tap on some words asks for.
    ///
    /// - Parameters:
    ///   - tap: What the words ask for.
    ///   - open: Opens the page of the system settings with the calendar access.
    func take(_ tap: Tap, open: () -> Void) {
        guard hold.meansButton(at: now()) else { return }
        switch tap {
        case .step(let step): take(step)
        case .accessQuestion: Task { await self.askForAccess() }
        case .systemSettings: open()
        case .change(let change): take(change)
        case .start(let proposal): start(proposal)
        }
    }

    private func askForAccess() async {
        do { try await model.requestAccess() } catch { Self.report(error) }
    }
}
