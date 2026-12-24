import Observation

/// The newest answer to a question that is asked again whenever something changes.
@MainActor
@Observable
final class Newest<Answer: Sendable> {
    /// The answer to the latest question that has been answered, or nil before the first one.
    private(set) var answer: Answer?

    private var asked = 0
    private var answered = 0

    /// Asks now and after each change of a demand, until the task is cancelled.
    ///
    /// Several calls can run at the same time, for example one for each window. Their answers can
    /// overtake each other, but an older one never replaces a newer one.
    ///
    /// - Parameters:
    ///   - demand: Everything that the answer depends on, or nil while there is nothing to ask.
    ///   - pause: How long a change waits for others, so that they share an answer.
    ///   - ask: Returns the answer to a demand.
    func follow<Demand: Equatable & Sendable>(
        _ demand: @escaping @MainActor @Sendable () -> Demand?,
        pause: Duration,
        ask: @MainActor (Demand) async -> Answer,
    ) async {
        var last: Demand?
        for await _ in Observations(demand) {
            guard (try? await Task.sleep(for: pause)) != nil else { return }
            guard let current = demand(), current != last else { continue }
            last = current
            asked += 1
            let number = asked
            let found = await ask(current)
            guard !Task.isCancelled else { return }
            guard number > answered else { continue }
            answered = number
            answer = found
        }
    }

    deinit {
        // Nothing has to be given back.
    }
}
