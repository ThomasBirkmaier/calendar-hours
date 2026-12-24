import EventKit
import HoursCore

/// The event store of the device with its answers in the form of the core.
struct EventKitStore: CalendarStore {
    /// The only event store of the process.
    let store: EKEventStore
    /// Whether the system has asked for full access and did not get it.
    let isRefused: Bool

    /// Whether the app may read the events at the moment.
    var access: CalendarAccess {
        CalendarAccess(EKEventStore.authorizationStatus(for: .event), isRefused: isRefused)
    }

    /// The calendars that hold events.
    var calendars: [DeviceCalendar] {
        store.calendars(for: .event).map(DeviceCalendar.init)
    }

    /// Returns the events that touch at most four years, for which EventKit answers in full.
    func events(on days: ClosedRange<Day>, clock: DayClock) -> FoundEvents {
        let predicate = store.predicateForEvents(
            withStart: clock.start(of: days.lowerBound),
            end: clock.start(of: days.upperBound.advanced(by: 1)),
            calendars: nil,
        )
        let found = store.events(matching: predicate)
        return FoundEvents(
            found.compactMap { CalendarEvent($0, clock: clock) },
            in: Set(Set(found.compactMap(\.calendar)).map(DeviceCalendar.init)),
        )
    }
}
