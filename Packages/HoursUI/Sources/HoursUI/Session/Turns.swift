/// Does one thing after the other, also when doing one of them asks for the next.
///
/// A new value of an observed object can make SwiftUI update its views at once. Their actions then
/// call the object while it is still in the middle of its change.
@MainActor
final class Turns {
    private var waiting: [() -> Void] = []

    /// Does the work now, or right after the work that is being done.
    func take(_ work: @escaping () -> Void) {
        waiting.append(work)
        guard waiting.count == 1 else { return }
        while let next = waiting.first {
            next()
            waiting.removeFirst()
        }
    }

    deinit {
        // Nothing has to be given back.
    }
}
