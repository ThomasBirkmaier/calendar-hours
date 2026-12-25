import Observation

/// Counts the steps while a finger holds a button.
///
/// The finger has to stay for a moment before the first step. So a tap never counts one.
@MainActor
@Observable
final class HeldRun {
    /// How many steps the finger has held the button for, or 0 while nothing is held.
    private(set) var steps = 0
    /// Whether the last touch has counted steps, so that its end is no tap.
    private(set) var hasRun = false
    /// Whether the figure counts no more, although the finger still holds the button.
    private var isStopped = false

    private let clock: any Clock<Duration>

    /// Creates a run that waits by a clock.
    init(clock: any Clock<Duration>) {
        self.clock = clock
    }

    /// Counts until the task is cancelled because the finger has left.
    func run() async {
        end()
        rest()
        isStopped = false
        guard (try? await clock.sleep(for: .seconds(StepDesign.delay))) != nil else { return }
        while !Task.isCancelled, !isStopped {
            steps += 1
            hasRun = true
            guard (try? await clock.sleep(for: .seconds(StepDesign.pace))) != nil else { return }
        }
    }

    /// Ends the run, once the setting has taken its steps or has changed otherwise.
    func end() {
        steps = 0
        isStopped = true
    }

    /// Lets the next tap count again.
    func rest() { hasRun = false }

    deinit {
        // Nothing has to be given back.
    }
}
