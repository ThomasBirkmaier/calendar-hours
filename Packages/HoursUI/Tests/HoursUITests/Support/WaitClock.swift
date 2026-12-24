import Foundation
import Synchronization

/// A clock for waits that only a test turns, so that no wait depends on how busy the machine is.
final class WaitClock: Clock {
    private struct Sleeper {
        let end: Instant
        let wake: CheckedContinuation<Void, any Error>
    }

    private struct State {
        var now = Instant(offset: .zero)
        var sleepers: [UUID: Sleeper] = [:]
    }

    /// A time of this clock.
    struct Instant: InstantProtocol {
        /// The time since the clock was made.
        let offset: Duration

        static func < (left: Self, right: Self) -> Bool { left.offset < right.offset }

        func advanced(by duration: Duration) -> Self { Self(offset: offset + duration) }

        func duration(to other: Self) -> Duration { other.offset - offset }
    }

    private let state = Mutex(State())

    var now: Instant { state.withLock(\.now) }

    let minimumResolution = Duration.zero

    func sleep(until deadline: Instant, tolerance _: Duration?) async throws {
        let name = UUID()
        try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { wake in
                keep(Sleeper(end: deadline, wake: wake), as: name)
            }
        } onCancel: {
            let sleeper = state.withLock { $0.sleepers.removeValue(forKey: name) }
            sleeper?.wake.resume(throwing: CancellationError())
        }
    }

    private func keep(_ sleeper: Sleeper, as name: UUID) {
        state.withLock { state in
            if Task.isCancelled {
                sleeper.wake.resume(throwing: CancellationError())
            } else {
                state.sleepers[name] = sleeper
            }
        }
    }

    /// Turns the clock on once somebody waits, and lets those whose time is over go on.
    func go(on duration: Duration) async throws {
        while state.withLock(\.sleepers.isEmpty) {
            // The time limit of a test cancels it when nobody ever waits.
            try Task.checkCancellation()
            await Task.yield()
        }
        state.withLock { state in
            state.now = state.now.advanced(by: duration)
            for (name, sleeper) in state.sleepers where sleeper.end <= state.now {
                state.sleepers[name] = nil
                sleeper.wake.resume()
            }
        }
        try await Task.sleep(for: .milliseconds(30))
    }

    deinit {
        // Nothing has to be given back.
    }
}
