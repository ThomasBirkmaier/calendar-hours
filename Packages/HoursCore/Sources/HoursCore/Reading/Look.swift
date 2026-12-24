/// One look at a store, whose answers can come from more than one state.
struct Look {
    /// Three years.
    ///
    /// Of a question for more than four years, EventKit answers the first four and says nothing
    /// about the rest.
    private static let daysInQuestion = 1_096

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
        let questions = days.flatMap(Self.questions)
        // An event is in the answer to each question that it touches, and belongs to the first one.
        let found = questions.enumerated()
            .flatMap { index, range in
                store.events(in: clock.interval(of: range), clock: clock)
                    .filter { event in
                        let touched = event.days(by: clock)
                        return questions.firstIndex { $0.overlaps(touched) } == index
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

    /// Splits days into ranges for which a store answers in full.
    private static func questions(for days: ClosedRange<Day>) -> [ClosedRange<Day>] {
        stride(from: days.lowerBound, through: days.upperBound, by: daysInQuestion)
            .map { first in
                first...min(first.advanced(by: daysInQuestion - 1), days.upperBound)
            }
    }
}
