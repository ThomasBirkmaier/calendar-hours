import HoursCore
import HoursDevice
import Testing

@Suite("The year of the invented calendars", .timeLimit(.minutes(1)))
struct InventedYearTests {
    /// The day of the design.
    private static let october = Day(14, in: Month(10, of: 2_026))

    /// Returns the days of about a year, most of them before a day.
    private static func year(around today: Day) -> ClosedRange<Day> {
        today.advanced(by: -300)...today.advanced(by: 75)
    }

    /// Returns the days of the all-day events with a title in the year around a day.
    private static func days(_ title: String, around today: Day) async -> [Day] {
        await InventedSource(today: today)
            .snapshot(of: [year(around: today)], clock: .current)
            .events
            .compactMap { event in
                guard case .allDay(let days) = event.time else { return nil }
                return event.title == EventTitle(title) ? days.lowerBound : nil
            }
    }

    /// Returns the figures of the period of a unit in which a day lies, for a day that is today.
    private static func summary(
        of unit: Period.Unit,
        with day: Day,
        today: Day,
    ) async throws -> HoursSummary {
        let period = Period(unit, containing: day)
        let snapshot = await InventedSource(today: today)
            .snapshot(of: [period.days], clock: .current)
        let reading = Reading(snapshot, settings: try InventedSource.settings(today: today))
        return try #require(reading.evaluation?.summary(of: period))
    }

    @Test(arguments: [Day.wednesday, .monday, october, october.advanced(by: 4)])
    func `this week is that of the design whatever day today is`(today: Day) async throws {
        let week = ShownFigures(try await Self.summary(of: .week, with: today, today: today))
        #expect((week.actual, week.target) == ("37.5", "36") && week.attendance == "60")
    }

    @Test
    func `the October of the design has its hours and its days on site`() async throws {
        let (day, today) = (Self.october, Self.october)
        let month = ShownFigures(try await Self.summary(of: .month, with: day, today: today))
        #expect((month.actual, month.target) == ("152.8", "151.2") && month.attendance == "59")
        let year = ShownFigures(try await Self.summary(of: .year, with: day, today: today))
        #expect((year.actual, year.target) == ("1,427.3", "1,672") && year.attendance == "63")
    }

    @Test
    func `hardly any two weeks are alike`() async throws {
        var hours: Set<Duration> = []
        for weeks in 0..<40 {
            let day = Self.october.advanced(by: -7 * weeks)
            let week = try await Self.summary(of: .week, with: day, today: Self.october)
            let actual = try #require(week.actual)
            #expect(actual == .zero || actual > .seconds(24 * 3_600))
            #expect(actual < .seconds(45 * 3_600))
            hours.insert(actual)
        }
        #expect(hours.count > 20)
    }

    @Test
    func `the year before looks like this one`() async throws {
        let last = Self.october.advanced(by: -45 * 7)
        let before = try await Self.summary(of: .week, with: last, today: Self.october)
        #expect(before.attendance?.attendanceDays == 3)
        #expect(try #require(before.actual) > .seconds(36 * 3_600))
    }

    @Test
    func `the vacation and the sick days move with today, and a holiday keeps its date`() async {
        let later = Day.wednesday.advanced(by: 28)
        for title in ["Vacation", "Sick"] {
            let days = await Self.days(title, around: .wednesday)
            #expect(days.count > 2)
            #expect(await Self.days(title, around: later) == days.map { $0.advanced(by: 28) })
        }
        let epiphany = [Day(6, in: .january2027)]
        #expect(await Self.days("Epiphany", around: .wednesday) == epiphany)
        #expect(await Self.days("Epiphany", around: later) == epiphany)
    }

    @Test(arguments: [
        ("New Year", 1, 1), ("Epiphany", 6, 1), ("Carnival Monday", 16, 2), ("Good Friday", 3, 4),
        ("Easter Monday", 6, 4), ("Labour Day", 1, 5), ("Ascension Day", 14, 5),
        ("Whit Monday", 25, 5), ("Corpus Christi", 4, 6), ("Day of Repentance", 18, 11),
    ])
    func `each holiday of 2026 is there once, on its date`(title: String, day: Int, month: Int)
        async
    {
        let holiday = Day(day, in: Month(month, of: 2_026))
        #expect(await Self.days(title, around: Day(1, in: Month(10, of: 2_026))) == [holiday])
    }

    @Test
    func `the titles are neutral`() async {
        let days = Self.year(around: Self.october)
        let snapshot = await InventedSource(today: Self.october)
            .snapshot(of: [days], clock: .current)
        let titles = Set(snapshot.events.map(\.title.text))
        #expect(
            titles == [
                "Focus", "Workshop", "Project North", "Project South", "Review", "Train", "Sick",
                "Vacation",
                "Running", "Strength", "Cycling", "Swimming", "Course", "Reading", "Rehearsal",
                "Market", "Dinner", "New Year", "Epiphany", "Carnival Monday", "Good Friday",
                "Easter Monday", "Labour Day", "Ascension Day", "Whit Monday", "Corpus Christi",
                "Day of Repentance", "Christmas Eve", "Christmas Day", "New Year’s Eve",
            ]
        )
    }
}
