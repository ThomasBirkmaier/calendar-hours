import Foundation
import HoursCore
import Testing

@Suite("Show the time with the commute")
struct TimeWithCommuteTests {
    private var scenario = Scenario()

    init() throws {
        try scenario.setTarget(40, from: .january2027)
        scenario.assign(.commute, to: Scenario.commute)
    }

    @Test(arguments: CommuteWeek.commuting)
    mutating func `[SR-ffd7e36d99bb/AK-zjn7] [SR-ffd7e36d99bb/AK-nkn3] no minute counts twice`(
        week: CommuteWeek
    ) throws {
        week.fill(&scenario)
        #expect(try figures() == week.figures)
    }

    @Test(arguments: CommuteWeek.notCommuting)
    mutating func `[SR-ffd7e36d99bb/AK-x8v8] without a commute event there is none`(
        week: CommuteWeek
    ) throws {
        week.fill(&scenario)
        #expect(try figures() == week.figures)
    }

    @Test
    mutating func `[SR-ffd7e36d99bb/AK-s75s] the ways before and after work count`() throws {
        scenario.add("Project work", on: .monday, at(8)..<at(12))
        scenario.add("Train", on: .monday, at(7, 15)..<at(8), in: Scenario.commute)
        scenario.add("Train", on: .monday, at(12)..<at(12, 45), in: Scenario.commute)
        #expect(try shown(.week, of: .monday).actual == "4")
        #expect(try shown(.week, of: .monday).withCommute == "5.5")
    }

    @Test
    mutating func `[SR-9cdeeff5da11/AK-t0kr] it is rounded from its own exact value`() throws {
        scenario.add("Project", on: .monday, at(8)..<at(12))
        scenario.add("Train", on: .monday, at(7, 57)..<at(8), in: Scenario.commute)
        #expect(try scenario.record(of: .monday).withCommute == .seconds(14_580))
        #expect(try shown(.week, of: .monday).actual == "4")
        #expect(try shown(.week, of: .monday).withCommute == "4.1")
        #expect(try shown(.week, of: .monday).attendance == "100")
    }

    @Test
    mutating func `over midnight each day has its part, and the way starts on one`() throws {
        scenario.add("Project", on: .tuesday, at(18)..<at(23, 30))
        scenario.add("Train", on: .tuesday, at(23, 30)..<at(24, 30), in: Scenario.commute)
        #expect(try scenario.record(of: .tuesday).withCommute == .hours(6))
        #expect(try scenario.record(of: .tuesday).attendance == .onSite)
        #expect(try scenario.record(of: .wednesday).withCommute == .seconds(1_800))
        #expect(try scenario.record(of: .wednesday).attendance == nil)
        #expect(try shown(.week, of: .monday).actual == "5.5")
        #expect(try shown(.week, of: .monday).withCommute == "6.5")
        #expect(try shown(.week, of: .monday).attendance == "100")
    }

    @Test
    mutating func `[SR-ffd7e36d99bb/AK-fhtg] over midnight each week has its part`() throws {
        let sunday = Day.monday.advanced(by: -1)
        scenario.add("Train", on: sunday, at(23, 30)..<at(24, 30), in: Scenario.commute)
        scenario.add("Project", on: .monday, at(8)..<at(12))
        #expect(try shown(.week, of: .monday).withCommute == "4.5")
        #expect(try shown(.week, of: .monday).attendance == "0")
        #expect(try scenario.record(of: .monday).attendance == .atHome)
        #expect(try shown(.week, of: sunday).actual == "0")
        #expect(try shown(.week, of: sunday).withCommute == "0.5")
    }

    @Test
    mutating func `a change of the clocks counts as the time that really passes`() throws {
        let berlin = try #require(TimeZone(identifier: "Europe/Berlin"))
        scenario.clock = DayClock(timeZone: berlin)
        let time = CalendarEvent.Time(
            from: try Date("2027-03-28T01:30:00+01:00", strategy: .iso8601),
            to: try Date("2027-03-28T03:30:00+02:00", strategy: .iso8601),
        )
        scenario.events = [.init(calendar: Scenario.commute, title: .init("Train"), time: time)]
        let sunday = Day(28, in: .march2027)
        #expect(try shown(.week, of: sunday).actual == "0")
        #expect(try shown(.week, of: sunday).withCommute == "1")
        #expect(try shown(.week, of: sunday).attendance == nil)
    }

    @Test
    mutating func `[SR-ffd7e36d99bb/AK-xnf1] a month adds up its own days`() throws {
        for day in Month.february2027.days.prefix(18) {
            scenario.add("Project", on: day, at(8)..<at(16, 20))
            scenario.addCommute(on: [day])
        }
        scenario.addWork(on: [Month.march2027.first])
        scenario.addCommute(on: [Month.march2027.first])
        #expect(try shown(.month, of: Month.february2027.first).actual == "150")
        #expect(try shown(.month, of: Month.february2027.first).withCommute == "168")
    }

    @Test
    mutating func `[SR-ffd7e36d99bb/AK-myyt] a year adds up its own days`() throws {
        let days = Period(.year, containing: .monday).days
        for day in days.prefix(150) {
            scenario.add("Project", on: day, at(8)..<at(17, 20))
        }
        scenario.addCommute(on: [.newYearsEve] + days.prefix(150))
        #expect(try shown(.year, of: .monday).actual == "1,400")
        #expect(try shown(.year, of: .monday).withCommute == "1,550")
    }

    @Test
    mutating func `a week over a change of month gives each month its days`() throws {
        let march = Month.march2027.days.upperBound
        scenario.addCommute(on: [march, march.advanced(by: 1)])
        scenario.addWork(on: [march])
        #expect(try shown(.week, of: march).withCommute == "10")
        #expect(try shown(.month, of: march).withCommute == "9")
        #expect(try shown(.month, of: Month.april2027.first).withCommute == "1")
    }

    /// Returns all figures of the week and what each of its days is.
    private func figures() throws -> CommuteWeek.Figures {
        let shown = try shown(.week, of: .monday)
        let days = try (Day.monday ... .sunday).map { try scenario.record(of: $0) }
        return .init(
            actual: shown.actual,
            target: shown.target,
            withCommute: shown.withCommute,
            onSite: days.filter { $0.attendance == .onSite }.map(\.day),
            atHome: days.filter { $0.attendance == .atHome }.map(\.day),
            off: days.filter { $0.attendance == .dayOff }.map(\.day),
            rate: shown.attendance,
        )
    }

    /// Returns the figures of a period, whose hours are also those made straight from the events.
    private func shown(_ unit: Period.Unit, of day: Day) throws -> ShownFigures {
        let period = Period(unit, containing: day)
        let summary = try #require(scenario.evaluation(of: period.days).summary(of: period))
        let direct = DirectSums(over: period, of: scenario)
        #expect(summary.actual == direct.actual)
        #expect(summary.withCommute == direct.withCommute)
        return ShownFigures(summary)
    }
}
