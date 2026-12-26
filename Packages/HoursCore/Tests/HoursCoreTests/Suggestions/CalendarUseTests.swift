import Foundation
import HoursCore
import Testing

/// How long each calendar was used, on Wednesday, 13 January 2027.
@Suite("How long each calendar was used in this year")
struct CalendarUseTests {
    private static let garden = CalendarID("Garden")
    private static let choir = CalendarID("Choir")

    private let clock = DayClock(timeZone: .current)
    private var store = ChangingStore.Content()

    private var use: CalendarUse {
        use(on: .wednesday, at: Month.january2027.first)
    }

    init() {
        store.calendars = ["Choir", "Garden"].map { Self.calendar($0) }
    }

    private static func calendar(_ title: String, in account: String = "Home") -> DeviceCalendar {
        DeviceCalendar(
            id: CalendarID(account == "Home" ? title : "\(title) in \(account)"),
            description: CalendarDescription(title: title, account: account),
        )
    }

    @Test
    mutating func `overlapping events of this year count once and those of other years not`() {
        add(on: .monday, at(9)..<at(12), in: Self.garden)
        add(on: .monday, at(11)..<at(13), in: Self.garden)
        add(on: Day(31, in: Month(12, of: 2_027)), at(9)..<at(10), in: Self.garden)
        add(on: .newYearsEve, at(20)..<at(26), in: Self.garden)
        #expect(use.hours == [Self.garden: .hours(4 + 1 + 2)])
        #expect(use.calendars == [Self.garden])
    }

    @Test
    mutating func `the hours are those that the opened year shows`() {
        add(on: .monday, at(9)..<at(9), in: Self.choir)
        add(on: .newYearsEve, at(20)..<at(26), in: Self.garden)
        let year = Period(.year, containing: .wednesday)
        let snapshot = snapshot(on: .wednesday, at: year.days.lowerBound)
        let reading = Reading(snapshot, settings: SettingsDocument())
        #expect(use.hours == [Self.garden: .hours(2), Self.choir: .zero])
        #expect(reading.evaluation?.summary(of: year)?.otherCalendars == use.hours)
    }

    @Test
    mutating func `a calendar that is only used in the year before or after has no hours`() {
        add(on: Day(1, in: Month(1, of: 2_026)), at(9)..<at(10), in: Self.garden)
        add(on: Day(31, in: Month(12, of: 2_028)), at(9)..<at(10), in: Self.choir)
        #expect(use.calendars == [Self.garden, Self.choir])
        #expect(use.hours.isEmpty)
    }

    @Test
    mutating func `a calendar that is only used in years further away is not among them`() {
        add(on: Day(31, in: Month(12, of: 2_025)), at(9)..<at(24), in: Self.garden)
        add(on: Day(1, in: Month(1, of: 2_029)), at(0)..<at(10), in: Self.choir)
        // The person looks at 2025 and then at 2029, so the events of these years are read.
        for year in [2_025, 2_029] {
            let shown = use(on: .wednesday, at: Day(1, in: Month(6, of: year)))
            #expect(shown.calendars.isEmpty && shown.hours.isEmpty)
        }
    }

    @Test
    mutating func `a calendar with only all-day events is not among them`() {
        let days = Day.monday ... .friday
        store.events = [.init(calendar: Self.garden, title: .init("Trip"), time: .allDay(days))]
        #expect(use.calendars.isEmpty && use.hours.isEmpty)
    }

    @Test
    mutating func `the most hours come first, then the name, then the account`() {
        let twins = [Self.calendar("Garden", in: "Web"), Self.calendar("Garden", in: "Cloud")]
        store.calendars += twins + ["ábacus", "Zoo", "Archive", "Boats"].map { Self.calendar($0) }
        add(on: .monday, at(9)..<at(10), in: Self.garden)
        add(on: .monday, at(9)..<at(12), in: CalendarID("Zoo"))
        add(on: .monday, at(9)..<at(9), in: CalendarID("Boats"))
        for twin in twins { add(on: .monday, at(9)..<at(10), in: twin.id) }
        add(on: .newYearsEve, at(9)..<at(10), in: CalendarID("Archive"))
        let expected = [
            "Zoo", "Garden in Cloud", "Garden", "Garden in Web", "Boats", "ábacus", "Archive",
            "Choir",
        ]
        #expect(use.sorted(store.calendars).map(\.id.rawValue) == expected)
        #expect(use.sorted(store.calendars.reversed()).map(\.id.rawValue) == expected)
    }

    @Test
    mutating func `without access no calendar is known`() {
        add(on: .monday, at(9)..<at(12), in: Self.garden)
        store.access = .denied
        #expect(use.calendars.isEmpty && use.hours.isEmpty)
    }

    /// Adds an event; the times are minutes since the start of the day.
    private mutating func add(on day: Day, _ time: Range<Int>, in calendar: CalendarID) {
        let start = clock.start(of: day)
        let interval = CalendarEvent.Time(
            from: start + Double(time.lowerBound * 60),
            to: start + Double(time.upperBound * 60),
        )
        store.events.append(.init(calendar: calendar, title: .init("Event"), time: interval))
    }

    /// Returns the use of the calendars on a day while the week of another one is on show.
    private func use(on today: Day, at shown: Day) -> CalendarUse {
        CalendarUse(snapshot(on: today, at: shown))
    }

    private func snapshot(on today: Day, at shown: Day) -> Snapshot {
        let device = ChangingStore()
        device.content = store
        return Snapshot(
            of: Period(.week, containing: shown).daysToRead(today: today),
            clock: clock,
            at: clock.start(of: today) + 3_600,
            in: device,
        )
    }
}
