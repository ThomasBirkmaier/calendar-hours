import Foundation
import HoursCore
import Testing

@testable import HoursScreen

struct WeekColumnTests {
    private var scenario = Scenario()
    private let week = Period(.week, containing: Day(14, 10, 2_026))

    /// Creates the week of today: Monday on site, Tuesday off, Saturday and today with work.
    init() {
        let monday = week.days.lowerBound
        let tuesday = monday.advanced(by: 1)
        scenario.addCommute(on: monday)
        scenario.add("Project", on: monday, at(8)..<at(16))
        scenario.addAllDay("Vacation", on: tuesday...tuesday)
        scenario.add("Project", on: scenario.today, at(9)..<at(13))
        scenario.add("Project", on: monday.advanced(by: 5), at(9)..<at(11))
    }

    @Test
    mutating func `a week shows its days as the evaluation has them`() throws {
        try scenario.setTarget(35)
        let column = try #require(WeekColumn(week, scenario.facts))
        var days =
            WeekColumn.of([
                (8, .onSite), (0, .off), (4, .home), (0, .open), (0, .open), (2, nil), (0, nil),
            ])
            .days
        days[1].reason = .vacation
        #expect(column.days == days)
        #expect(column.target == 28 && column.fullTarget == 35)
        #expect(column.stack.map(\.weekday) == [.monday, .saturday, .wednesday])
        #expect(column.hours == 14)
    }

    @Test
    mutating func `without days on site every day is full, and later ones lie below earlier ones`()
        throws
    {
        scenario.assign(nil, to: Scenario.commute)
        let column = try #require(WeekColumn(week, scenario.facts))
        #expect(!column.countsDaysOnSite && column.stack.allSatisfy { $0.look.filled == 1 })
        #expect(column.stack.map(\.weekday) == [.saturday, .wednesday, .monday])
        #expect(column.stack.allSatisfy { column.passing($0) == 0 } && column.idle.isEmpty)
        // While a calendar is missing, a commute still says which of the days are on site.
        scenario.assign(.commute, to: Scenario.commute)
        scenario.removeCalendar(Scenario.holidays)
        let certain = try #require(WeekColumn(week, scenario.facts))
        #expect(certain.countsDaysOnSite && certain.stack.map(\.look.filled) == [1, 0, 0])
    }

    @Test
    func `a week without a weekly target has no target`() throws {
        let column = try #require(WeekColumn(week, scenario.facts))
        #expect(column.target == nil && column.hours == 14)
    }

    @Test
    func `a week that has not been read has no column`() {
        #expect(WeekColumn(week.advanced(by: 500), scenario.facts) == nil)
    }

    @Test
    func `a week reaches its target when its figures say so`() {
        let format = HoursFormat(locale: Locale(identifier: "en_US"))
        for target in [37.2, 29.84, 40] {
            for minutes in stride(from: 1_700.0, through: 2_460, by: 1) {
                let column = WeekColumn.of([(minutes / 60, .home)], target: target)
                let missing = format.shownDifference(
                    .seconds(minutes * 60),
                    .seconds((target * 3_600).rounded()),
                )
                #expect(column.reachesTarget == (missing >= .zero))
            }
        }
        #expect(!WeekColumn.of([(8, .home)], target: nil).reachesTarget)
    }

    @Test(arguments: [40.0, 39.97, 39.92, 36], [32.0, 31.97, 31.92, 28])
    func `on the way to other hours and another target a week reaches it or misses it once`(
        last: Double,
        next: Double,
    ) {
        let weeks = [
            WeekColumn.of([(last, .home)], target: 40), .of([(next, .home)], target: 32),
        ]
        for (first, second) in [(weeks[0], weeks[1]), (weeks[1], weeks[0])] {
            let way = stride(from: 0.0, to: 1, by: 0.01).map { first.mixed(with: second, $0) }
            let reaches = (way + [second]).map(\.reachesTarget)
            let turns = zip(reaches, reaches.dropFirst()).filter { $0 != $1 }.count
            #expect(reaches[0] == first.reachesTarget)
            #expect(turns == (first.reachesTarget == second.reachesTarget ? 0 : 1))
            // How much it is one of both goes evenly.
            let parts = (way + [second]).map(\.reached)
            let steps = zip(parts, parts.dropFirst()).map { abs($1 - $0) }
            #expect(steps.allSatisfy { $0 < 0.011 })
        }
    }

    @Test(
        arguments: [(40.0, 1.0), (39.97, 1), (39.92, 0), (36, 0)],
        [(39.97, 1.0), (32, 0)],
    )
    func `a week without a target yet or any more is measured by the one that comes or goes`(
        last: (hours: Double, reached: Double),
        next: (hours: Double, reached: Double),
    ) {
        let before = WeekColumn.of([(last.hours, .home)], target: 40)
        let after = WeekColumn.of([(next.hours, .home)], target: nil)
        for part in [0.0, 0.01, 0.5, 0.99] {
            let columns = [before.mixed(with: after, part), after.mixed(with: before, 1 - part)]
            let share = last.reached.mixed(with: next.reached, part)
            #expect(columns.allSatisfy { abs($0.reached - share) < 1e-6 })
            #expect(columns.allSatisfy { $0.reachesTarget == (share == 1) })
        }
    }
}
