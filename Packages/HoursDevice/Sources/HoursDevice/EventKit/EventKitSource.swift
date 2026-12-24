import EventKit
public import HoursCore
import Synchronization

/// The calendars of this device.
///
/// It owns the only event store of the process. No object of EventKit leaves it.
public actor EventKitSource: CalendarSource {
    /// The only source of the process.
    public static let shared = EventKitSource()

    private let store = EKEventStore()
    /// Whether the system came back from its question without full access.
    ///
    /// The system still calls the access write-only then, although it does not ask a second time.
    private let isRefused = Mutex(false)

    /// Whether the app may read the events at the moment.
    nonisolated public var access: CalendarAccess {
        CalendarAccess(
            EKEventStore.authorizationStatus(for: .event),
            isRefused: isRefused.withLock(\.self),
        )
    }

    private init() {
        // The store is all it needs.
    }

    /// Lets the system ask the user for full access, if the access is undecided.
    ///
    /// - Returns: The access after the answer of the user.
    /// - Throws: The error of the system when it could not ask.
    public func requestAccess() async throws -> CalendarAccess {
        if access == .undecided {
            let isGranted = try await store.requestFullAccessToEvents()
            isRefused.withLock { $0 = !isGranted }
        }
        return access
    }

    /// Returns the access, the calendars and the events of some days as they are at one moment.
    public func snapshot(of days: [ClosedRange<Day>], clock: DayClock) -> Snapshot {
        Snapshot(of: days, clock: clock, at: .now, in: EventKitStore(store: store, source: self))
    }

    /// Returns a stream that says when the events, the calendars or the access may have changed.
    nonisolated public func changes() -> AsyncStream<Void> {
        NotificationCenter.default.signals(of: .EKEventStoreChanged)
    }
}
