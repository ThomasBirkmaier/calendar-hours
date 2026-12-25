import Observation

/// Counts how often the widgets are renewed.
@MainActor
@Observable
final class Renewals {
    private(set) var count = 0
    /// How many changes of the calendars the app knew at the newest one.
    private(set) var changes = 0

    /// Counts one more.
    func add() { count += 1 }

    /// Counts one more, at which the app knows of so many changes.
    func add(after changes: Int) {
        self.changes = changes
        add()
    }

    /// Waits until there has been one after so many changes.
    func reach(changes number: Int) async {
        for await isReached in Observations({ self.changes >= number }) where isReached { return }
    }

    /// Waits until there have been so many.
    func reach(_ number: Int) async {
        for await isReached in Observations({ self.count >= number }) where isReached { return }
    }

    deinit {
        // Nothing has to be given back.
    }
}
