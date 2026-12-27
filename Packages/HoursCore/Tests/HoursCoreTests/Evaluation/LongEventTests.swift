import Foundation
import HoursCore
import Testing

@Suite("Events that last for years")
struct LongEventTests {
    private static let calendars = ["Office", "Vacation", "Garden"]
        .map { DeviceCalendar(id: .init($0), description: .init(title: $0, account: "Home")) }

    private let clock = DayClock(timeZone: .current)
    private var settings = SettingsDocument()

    init() throws {
        settings.assign(.work, to: Self.calendars[0].description, at: .now)
        settings.assign(.vacation, to: Self.calendars[1].description, at: .now)
        try settings.setTarget(.hours(40), from: .january2027, at: .now)
    }

    /// Reads the years around a week while each calendar holds an event that began long before.
    private func snapshot(until end: Day, isAllDay: Bool) -> Snapshot {
        let start = Day(1, in: Month(9, of: 2_020))
        let hours = CalendarEvent.Time(from: clock.start(of: start), to: clock.start(of: end))
        let store = ChangingStore()
        store.content.calendars = Self.calendars
        store.content.events = Self.calendars.map { calendar in
            let time = isAllDay ? .allDay(start...end) : hours
            return CalendarEvent(calendar: calendar.id, title: EventTitle("Project"), time: time)
        }
        return Snapshot(
            of: Period(.week, containing: .wednesday).daysToRead(today: .wednesday),
            clock: clock,
            at: clock.start(of: .wednesday),
            in: store,
        )
    }

    @Test(.timeLimit(.minutes(1)), arguments: [false, true])
    func `one that ends in the year 9999 says the same as one that ends after the days read`(
        isAllDay: Bool
    ) throws {
        let snapshots = [2_030, 9_999]
            .map { snapshot(until: Day(1, in: Month(9, of: $0)), isAllDay: isAllDay) }
        #expect(CalendarUse(snapshots[0]) == CalendarUse(snapshots[1]))
        let evaluations = try snapshots.map { snapshot in
            try #require(Reading(snapshot, settings: settings).evaluation)
        }
        for unit in [Period.Unit.week, .month, .year] {
            let period = Period(unit, containing: .wednesday)
            let sums = evaluations.map { $0.summary(of: period) }
            #expect(sums[0] != nil && sums[0] == sums[1])
            for calendar in [nil, Self.calendars[2].id] {
                let titles = evaluations.map { $0.titles(of: calendar, in: period) }
                #expect(titles[0].map(\.hours) == titles[1].map(\.hours))
                // It began before the first day that is read, and still it is found, and only once.
                #expect(
                    titles.map { $0.flatMap(\.events).count }
                        == Array(repeating: isAllDay ? 0 : 1, count: 2)
                )
            }
        }
    }
}
