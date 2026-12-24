import EventKit
public import HoursCore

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
    private var isRefused = false

    /// Whether the app may read the events at the moment.
    public var access: CalendarAccess {
        CalendarAccess(EKEventStore.authorizationStatus(for: .event), isRefused: isRefused)
    }

    /// The calendars that hold events, none without access.
    public var calendars: [DeviceCalendar] {
        guard access == .granted else { return [] }
        return store.calendars(for: .event).map(DeviceCalendar.init)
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
            isRefused = try await !store.requestFullAccessToEvents()
        }
        return access
    }

    /// Returns the events that touch a range of days, none without access.
    public func events(on days: ClosedRange<Day>, clock: DayClock) -> [CalendarEvent] {
        // With write-only access a look for events would already ask the user for more.
        guard access == .granted else { return [] }
        return EventQuery.queries(for: days, clock: clock)
            .flatMap { query in
                let predicate = store.predicateForEvents(
                    withStart: query.interval.start,
                    end: query.interval.end,
                    calendars: nil,
                )
                return store.events(matching: predicate)
                    .filter { query.owns(eventFrom: $0.startDate) }
                    .compactMap { CalendarEvent($0, clock: clock) }
            }
    }

    /// Returns a stream that says when the events, the calendars or the access may have changed.
    nonisolated public func changes() -> AsyncStream<Void> {
        NotificationCenter.default.signals(of: .EKEventStoreChanged)
    }
}
