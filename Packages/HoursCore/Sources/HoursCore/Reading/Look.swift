/// One look at a store, whose answers can come from more than one state.
struct Look {
    /// The access after all answers.
    private(set) var access: CalendarAccess
    /// The calendars that were listed before and after the events, none without access.
    private(set) var calendars: [DeviceCalendar] = []
    /// The events of these calendars that touch the days, each one once.
    private(set) var events: [CalendarEvent] = []
    /// Whether nothing speaks for a change between the answers.
    private(set) var isOfOneState = true

    init(at days: [ClosedRange<Day>], clock: DayClock, in store: some CalendarStore) {
        access = store.access
        guard access == .granted else { return }
        let earlier = Set(store.calendars)
        // An event is in the answer for each range that it touches, and belongs to the first one.
        let found = days.enumerated()
            .flatMap { index, range in
                store.events(in: clock.interval(of: range), clock: clock)
                    .filter { event in
                        let touched = event.days(by: clock)
                        return days.firstIndex { $0.overlaps(touched) } == index
                    }
            }
        // Both are asked again, because a calendar that goes or an access that ends in between
        // would leave zero hours without a cause.
        let later = store.calendars
        access = store.access
        guard access == .granted else { return }
        calendars = later.filter(earlier.contains)
        let identifiers = Set(calendars.map(\.id))
        events = found.filter { identifiers.contains($0.calendar) }
        isOfOneState = Set(later) == earlier && events.count == found.count
    }
}
