import HoursCore

/// What an invented source holds at one moment, with one work calendar “Office”.
///
/// It answers only for the days that it is asked for.
struct FakeStore: CalendarStore {
    static let work = DeviceCalendar(
        id: CalendarID("office"),
        description: CalendarDescription(title: "Office", account: "Home"),
    )

    var access: CalendarAccess
    var calendars = [work]
    var events: [CalendarEvent]

    func events(on days: ClosedRange<Day>, clock: DayClock) -> FoundEvents {
        let found = events.filter { event in
            switch event.time {
            case .timed(let time): clock.days(in: time).overlaps(days)
            case .allDay(let touched): touched.overlaps(days)
            }
        }
        return FoundEvents(found, in: Set(calendars))
    }
}
