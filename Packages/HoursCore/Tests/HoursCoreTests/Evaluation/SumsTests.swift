import HoursCore
import Testing

@Suite("Every sum comes from the records of the days")
struct SumsTests {
    /// Thirteen months with both changes of the clocks and a turn of the year.
    private static let days = Day(1, in: .december2026)...Day(31, in: Month(12, of: 2_027))
    private static let weekly = [Month.january2027: 40, .april2027: 32, .may2027: 0]
    private static let others = [Scenario.training, Scenario.household]
    private static let titles = [
        "Project", " project", "Commute", "Sick", "Epiphany", "Elan", "Élan", "",
    ]

    /// Returns 400 events with any title and length in any calendar.
    private static func scenario(_ dice: inout Dice) throws -> Scenario {
        var scenario = Scenario()
        scenario.assign(.commute, to: Scenario.commute)
        scenario.select("Sick", in: .sickness)
        scenario.select("Epiphany", in: .holidays)
        for (month, hours) in weekly {
            try scenario.setTarget(hours, from: month)
        }
        let calendars =
            [Scenario.work, Scenario.work, Scenario.commute, Scenario.vacation, Scenario.holidays]
            + others
        for _ in 1...400 {
            let day = days.lowerBound.advanced(by: .random(in: -3...399, using: &dice))
            let title = Self.titles[.random(in: 0..<Self.titles.count, using: &dice)]
            let calendar = calendars[.random(in: 0..<calendars.count, using: &dice)]
            if Int.random(in: 1...4, using: &dice) == 1 {
                let last = day.advanced(by: .random(in: 0...3, using: &dice))
                scenario.addAllDay(title, on: day...last, in: calendar)
            } else {
                let start = Int.random(in: 0..<at(24), using: &dice)
                let length = [0, 45, at(3), at(24) - start, at(40)][
                    .random(in: 0...4, using: &dice)
                ]
                scenario.add(title, on: day, start..<start + length, in: calendar)
            }
        }
        return scenario
    }

    @Test(arguments: 1...8 as ClosedRange<UInt64>)
    func `the sums of any period are those made straight from the events`(seed: UInt64) throws {
        var dice = Dice(seed: seed)
        let scenario = try Self.scenario(&dice)
        let evaluation = scenario.evaluation(of: Self.days)
        for _ in 1...30 {
            let day = Self.days.lowerBound.advanced(by: .random(in: 7...389, using: &dice))
            let unit = Period.Unit.allCases[.random(in: 0...2, using: &dice)]
            let period = Period(day < .newYear ? .week : unit, containing: day)
            let direct = DirectSums(over: period, of: scenario)
            let summary = try #require(evaluation.summary(of: period))
            #expect(summary.actual == direct.actual)
            #expect(summary.withCommute == direct.withCommute)
            #expect(summary.target == direct.target(Self.weekly))
            #expect(summary.attendance?.attendanceDays ?? 0 == direct.attendance[0])
            #expect(summary.attendance?.recordedDays ?? 0 == direct.attendance[1])
            for calendar in Self.others {
                #expect(summary.otherCalendars[calendar] == direct.hours(of: calendar))
            }
            for calendar in Self.others + [nil] {
                let found = evaluation.titles(of: calendar, in: period).map(DirectSums.Title.init)
                #expect(found == direct.titles(of: calendar))
            }
        }
    }

    @Test(arguments: 1...8 as ClosedRange<UInt64>)
    func `whatever is left out, no figure of work and of the others changes`(seed: UInt64) throws {
        var dice = Dice(seed: seed)
        var scenario = try Self.scenario(&dice)
        scenario.calendars += Self.others
        let before = scenario.evaluation(of: Self.days)
        let leftOut = seed.isMultiple(of: 2) ? Self.others : [Scenario.training]
        for calendar in leftOut { scenario.leaveOut(calendar) }
        let after = scenario.evaluation(of: Self.days)
        for day in Self.days {
            #expect(after.record(of: day) == before.record(of: day))
        }
        let goal = try #require(OnSiteGoal(percent: 60))
        for month in (1...12).map({ Month($0, of: 2_027) }) {
            let period = Period(.month, containing: month.first)
            let (sums, known) = (after.summary(of: period), before.summary(of: period))
            #expect(sums?.actual == known?.actual && sums?.target == known?.target)
            #expect(sums?.withCommute == known?.withCommute)
            #expect(sums?.attendance == known?.attendance)
            #expect(
                sums?.otherCalendars == known?.otherCalendars.filter { !leftOut.contains($0.key) }
            )
            #expect(after.titles(of: nil, in: period) == before.titles(of: nil, in: period))
            let remaining = [after, before]
                .map { $0.remainingDays(in: month, goal: goal, today: month.first) }
            #expect(remaining[0] == remaining[1])
        }
    }

    @Test
    func `days with a gap have the sums of the periods that lie in them, and no other`() {
        var scenario = Scenario()
        scenario.addWork(on: Self.days)
        let weeks = [0, 1, 3].map { Period(.week, containing: .monday).advanced(by: $0) }
        let evaluation = Evaluation(
            of: weeks.map(\.days).joined(),
            events: scenario.events,
            rules: scenario.rules,
            clock: scenario.clock,
        )
        #expect(
            weeks.map { evaluation.summary(of: $0)?.actual } == [56, 56, 56].map(Duration.hours)
        )
        #expect(evaluation.summary(of: weeks[1].advanced(by: 1)) == nil)
        #expect(evaluation.summary(of: Period(.month, containing: .monday)) == nil)
        #expect(evaluation.record(of: weeks[2].days.lowerBound) != nil)
        #expect(evaluation.record(of: weeks[2].days.lowerBound.advanced(by: -1)) == nil)
        let first = weeks[0].days.lowerBound
        #expect(evaluation.covers(first...weeks[1].days.upperBound))
        #expect(!evaluation.covers(first...weeks[2].days.upperBound))
    }

    @Test
    func `days are evaluated whether the work calendar is there or not`() {
        var scenario = Scenario()
        scenario.removeCalendar(Scenario.work)
        let evaluation = scenario.evaluation(of: .monday ... .sunday)
        #expect(evaluation.covers(.monday ... .sunday) && evaluation.record(of: .monday) == nil)
        #expect(!evaluation.covers(.newYear ... .monday))
    }
}
