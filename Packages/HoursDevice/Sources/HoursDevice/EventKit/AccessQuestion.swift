import EventKit
import HoursCore
import Synchronization

/// The question of the system for full access, and what has come of it.
final class AccessQuestion: Sendable {
    private let status: @Sendable () -> EKAuthorizationStatus
    /// Whether the system came back from its question without full access.
    ///
    /// The system still calls the access write-only then, although it does not ask a second time.
    private let isRefused = Mutex(false)

    /// Whether the app may read the events at the moment.
    var access: CalendarAccess {
        CalendarAccess(status(), isRefused: isRefused.withLock(\.self))
    }

    /// Creates the question.
    ///
    /// - Parameter status: Returns the access that the system reports at the moment.
    init(status: @escaping @Sendable () -> EKAuthorizationStatus) {
        self.status = status
    }

    /// Asks the user, if the access is undecided.
    ///
    /// - Parameter request: Lets the system ask and returns whether the app got full access.
    /// - Throws: The error of `request`. The access is then as undecided as before.
    func ask(_ request: () async throws -> Bool) async throws {
        guard access == .undecided else { return }
        let isGranted = try await request()
        isRefused.withLock { $0 = !isGranted }
    }

    deinit {
        // Nothing has to be given back.
    }
}
