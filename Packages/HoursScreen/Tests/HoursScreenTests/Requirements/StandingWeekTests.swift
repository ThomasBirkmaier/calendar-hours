import HoursCore
import Testing

@testable import HoursScreen

/// The days of the week in a window with room for them on a Mac.
struct StandingWeekTests {
    private static let tuesday = Day(13, 10, 2_026)
    private static let training = CalendarID("Training")
    private static let workingDays: Set<Weekday> = [
        .monday, .tuesday, .wednesday, .thursday, .friday,
    ]

    private var scenario = Scenario()
    private let wednesday = Day(14, 10, 2_026)

    /// Returns the days as they stand in a window of a width after some steps.
    private func rows(after steps: [Step] = [], in width: Double = 1_120) -> [Weekday: StandingRow]
    {
        scenario.standingRows(in: .window(width), after: steps)
    }

    /// Adds “Focus” on Tuesday from 9 to 12 and, in the calendar “Training”, “Run” from 18 to
    /// 19:30.
    private mutating func addFocusAndRun() {
        scenario.add("Focus", on: Self.tuesday, at(9)..<at(12))
        scenario.calendars.append("Training")
        scenario.add("Run", on: Self.tuesday, at(18)..<at(19, 30), in: "Training")
    }

    @Test(arguments: [1_120.0, 756])
    mutating func `[SR-217b0933ea38/AK-pnn4] [SR-217b0933ea38/AK-kjtv] they stand`(width: Double) {
        addFocusAndRun()
        let days = rows(in: width)
        #expect(Set(days.keys) == Self.workingDays)
        #expect(days[.tuesday]?.names == ["Focus"] && days[.tuesday]?.texts.text == "3")
    }

    @Test
    mutating func `[SR-217b0933ea38/AK-fj74] in a narrow window they do not`() {
        addFocusAndRun()
        #expect(rows(in: 440).isEmpty)
    }

    @Test(arguments: [Place.Open.hours(.month), .attendance(.week)])
    mutating func `[SR-217b0933ea38/AK-yzyy] [SR-217b0933ea38/AK-vmsb] they stay`(open: Place.Open)
    {
        addFocusAndRun()
        let day = rows(after: [.tap(open)])[.tuesday]
        #expect(day?.names == ["Focus"] && day?.texts.text == "3")
    }

    @Test
    mutating func `[SR-217b0933ea38/AK-zgh0] a day of vacation says why it is off`() {
        scenario.addAllDay("Hiking", on: wednesday...wednesday)
        let day = rows()[.wednesday]
        #expect(day?.names == ["Hiking"] && day?.texts.dayOff?.kind == "Vacation")
    }

    @Test
    mutating func `[SR-217b0933ea38/AK-q973] without room for it an event of the day says why`() {
        scenario.addAllDay("Hiking", on: wednesday...wednesday)
        scenario.add("Focus", on: wednesday, at(7)..<at(21))
        #expect(rows()[.wednesday]?.names == ["Focus"])
        let day = rows(after: [.event(DayEvent(day: wednesday, position: 0))])[.wednesday]
        #expect(day?.read == ["07:00", "21:00", "Hiking, Focus"])
        // Like every reason it is read by its title, and a voice says that this is vacation.
        #expect(day?.texts.dayOff?.kind == "Vacation")
        #expect(
            day?.texts.spoken.contains(": 14 hours, Vacation, Hiking, Focus from 07:00") == true
        )
    }

    @Test
    mutating func `[SR-217b0933ea38/AK-rtgm] they show the calendar that is open`() {
        addFocusAndRun()
        let day = rows(after: [.tap(.other(Self.training, .week))])[.tuesday]
        #expect(day?.names == ["Run"] && day?.texts.text == "1.5")
    }

    @Test
    mutating func `[SR-eb5ae3eec25f/AK-tb2h] an event of another calendar shows its times`() {
        addFocusAndRun()
        let event = Step.event(DayEvent(day: Self.tuesday, position: 0))
        let day = rows(after: [.tap(.other(Self.training, .week)), event])[.tuesday]
        #expect(day?.names == ["Run"] && day?.read == ["Training", "18:00", "19:30"])
    }

    @Test
    mutating func `[SR-eb5ae3eec25f/AK-nt2h] they show each week of an open month`() {
        let days = [Day(2, 2, 2_027), Day(9, 2, 2_027)]
        scenario.today = days[0]
        scenario.calendars.append("Training")
        scenario.add("Run", on: days[0], at(18)..<at(19, 30), in: "Training")
        scenario.add("Ride", on: days[1], at(18)..<at(19, 30), in: "Training")
        let names = rows(after: [
            .tap(.hours(.month)), .tap(.other(Self.training, .month)),
            .visit(week: Weeks.number(of: days[1])),
        ])
        #expect(names.values.flatMap(\.names) == ["Ride"])
    }

    @Test
    mutating func `[SR-9537f7d274bb/AK-m60s] the space bar reads the event of a day`() throws {
        addFocusAndRun()
        let day = try #require(rows()[.tuesday])
        let read = rows(after: [day.texts.step])[.tuesday]
        #expect(read?.names == ["Focus"] && read?.read == ["09:00", "12:00"])
    }
}
