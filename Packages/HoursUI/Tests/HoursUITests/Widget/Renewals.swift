import Observation

/// Counts how often the widgets are renewed.
@MainActor
@Observable
final class Renewals {
    private(set) var count = 0

    /// Counts one more.
    func add() { count += 1 }

    /// Waits until there have been so many.
    func reach(_ number: Int) async {
        for await isReached in Observations({ self.count >= number }) where isReached { return }
    }

    deinit {
        // Nothing has to be given back.
    }
}
