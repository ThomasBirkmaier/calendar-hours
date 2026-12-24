/// One look at a store, whose answers can come from more than one state.
struct Look {
    /// The access after all answers.
    private(set) var access: CalendarAccess
    /// The calendars, none without access.
    private(set) var calendars: [DeviceCalendar] = []
    /// The events that touch the days, each one once, none without access.
    private(set) var events: [CalendarEvent] = []
    /// Whether nothing speaks for a change between the answers.
    private(set) var isOfOneState = true

    init(at days: [ClosedRange<Day>], clock: DayClock, in store: some CalendarStore) {
        access = store.access
        guard access == .granted else { return }
        let listed = store.calendars
        let answers = days.map { store.events(on: $0, clock: clock) }
        // Asked last as well, so that an access that ends in between never leaves zero hours.
        access = store.access
        guard access == .granted else {
            isOfOneState = false
            return
        }
        let identifiers = Set(listed.map(\.id))
        let unlisted = Set(answers.flatMap(\.calendars)).filter { !identifiers.contains($0.id) }
        isOfOneState = unlisted.isEmpty
        calendars = listed + unlisted.sorted { $0.id.rawValue < $1.id.rawValue }
        // An event is in the answer for each range that it touches, and belongs to the first one.
        events = answers.enumerated()
            .flatMap { index, answer in
                answer.events.filter { event in
                    let touched = event.days(by: clock)
                    return days.firstIndex { $0.overlaps(touched) } == index
                }
            }
    }
}
