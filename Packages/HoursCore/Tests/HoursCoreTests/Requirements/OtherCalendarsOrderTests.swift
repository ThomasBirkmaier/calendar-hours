import HoursCore
import Testing

@Suite("Name the other calendars in their order")
struct OtherCalendarsOrderTests {
    private var scenario = Scenario()
    private var titles = ["Training", "Household"]

    /// The calendars of the device, whose titles are also their identifiers.
    private var calendars: [DeviceCalendar] {
        titles.map { title in
            DeviceCalendar(
                id: CalendarID(title),
                description: CalendarDescription(title: title, account: "Cloud"),
            )
        }
    }

    /// Returns the titles of the calendars that are named beside the week of a day, in the year of
    /// another one.
    private func named(in dayOfWeek: Day = .monday, _ dayOfYear: Day = .monday) -> [String] {
        let week = Period(.week, containing: dayOfWeek)
        let year = Period(.year, containing: dayOfYear)
        let first = min(week.days.lowerBound, year.days.lowerBound)
        return scenario.evaluation(of: first...max(week.days.upperBound, year.days.upperBound))
            .otherCalendars(among: calendars, in: week, year)
            .map(\.description.title)
    }

    private mutating func add(_ hours: Int, on day: Day, in title: String) {
        scenario.add("Event", on: day, at(8)..<at(8 + hours), in: CalendarID(title))
    }

    @Test
    mutating func `[SR-a12787a3bdfc/AK-fnyb] the most hours in the year come first`() {
        for day in Month.march2027.days.prefix(9) { add(11, on: day, in: "Training") }
        for day in Month.march2027.days.prefix(19) { add(3, on: day, in: "Household") }
        add(1, on: .monday, in: "Training")
        add(3, on: .monday, in: "Household")
        #expect(named() == ["Training", "Household"])
        titles.reverse()
        #expect(named() == ["Training", "Household"])
    }

    @Test
    mutating func `[SR-a12787a3bdfc/AK-yt6k] the same hours follow the alphabet`() {
        titles = ["Training", "household", "Öfen", "Quiz"]
        for title in titles { add(6, on: .monday, in: title) }
        #expect(named() == ["household", "Öfen", "Quiz", "Training"])
    }

    @Test
    mutating func `namesakes with the same hours follow their accounts, as in the settings`() {
        let namesakes = ["Home", "Club"]
            .map { account in
                DeviceCalendar(
                    id: CalendarID(account),
                    description: CalendarDescription(title: "Diary", account: account),
                )
            }
        for calendar in namesakes { add(1, on: .monday, in: calendar.id.rawValue) }
        let year = Period(.year, containing: .monday)
        for all in [namesakes, namesakes.reversed()] {
            let named = scenario.evaluation(of: year.days)
                .otherCalendars(among: all, in: Period(.week, containing: .monday), year)
            #expect(named.map(\.description.account) == ["Club", "Home"])
        }
    }

    @Test
    mutating func `[SR-a12787a3bdfc/AK-jxgb] a calendar with events only in the year is named`() {
        add(1, on: Month.march2027.first, in: "Training")
        #expect(named() == ["Training"])
    }

    @Test
    mutating func `a calendar with events only in the week follows those of the year`() {
        titles = ["Archive", "Training"]
        add(9, on: .newYearsEve, in: "Archive")
        add(1, on: .newYear, in: "Training")
        #expect(named(in: .newYear, .newYear) == ["Training", "Archive"])
        #expect(named(in: .newYear, .newYearsEve) == ["Archive", "Training"])
        #expect(named(in: .monday, .newYear) == ["Training"])
    }

    @Test
    mutating func `as long as the year is not evaluated no calendar is named`() {
        add(1, on: .monday, in: "Training")
        let week = Period(.week, containing: .monday)
        let named = scenario.evaluation(of: week.days)
            .otherCalendars(among: calendars, in: week, Period(.year, containing: .monday))
        #expect(named.isEmpty)
    }
}
