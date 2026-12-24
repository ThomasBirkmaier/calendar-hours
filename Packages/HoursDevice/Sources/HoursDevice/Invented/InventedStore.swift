import HoursCore

/// What the invented source holds at one moment.
struct InventedStore: CalendarStore {
    /// Whether the app may read the events.
    let access: CalendarAccess
    /// The day around which the vacation and the holiday lie.
    let today: Day

    /// The calendars that hold events.
    var calendars: [DeviceCalendar] {
        InventedCalendar.allCases.map(\.onDevice)
    }

    /// Returns the events that touch a range of days.
    func events(on days: ClosedRange<Day>, clock: DayClock) -> FoundEvents {
        FoundEvents(
            days.flatMap { InventedDay(day: $0, today: today, clock: clock).events },
            in: Set(calendars),
        )
    }
}
