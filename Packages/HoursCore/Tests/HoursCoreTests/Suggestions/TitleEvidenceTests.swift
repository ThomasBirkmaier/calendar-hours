import Foundation
import HoursCore
import Testing

/// What the events say about their titles, on Wednesday, 13 January 2027.
struct TitleEvidenceTests {
    private var scenario = Scenario()

    private func evidence(for list: TitleList) -> [TitleEvidence] {
        TitleEvidence.all(
            for: list,
            in: scenario.events,
            rules: scenario.rules,
            clock: scenario.clock,
            today: .wednesday,
        )
    }

    private func usualStart() -> Duration? {
        evidence(for: .commute).first?.usualStart
            .map { start in
                let midnight = scenario.clock.start(of: scenario.clock.day(of: start))
                return .seconds(start.timeIntervalSince(midnight))
            }
    }

    @Test
    mutating func `a title that is used twice a day starts in the morning`() {
        for day in [Day.monday, .tuesday, .wednesday] {
            scenario.add("Train", on: day, at(17)..<at(18))
            scenario.add("Train", on: day, at(7, 15)..<at(8))
        }
        #expect(usualStart() == .hours(7) + .seconds(900))
    }

    @Test
    mutating func `an early start now and then is not the usual one`() {
        for day in [Day.monday, .tuesday, .wednesday, .thursday] {
            scenario.add("Train", on: day, at(8)..<at(9))
        }
        scenario.add("Train", on: .friday, at(5)..<at(6))
        #expect(usualStart() == .hours(8))
    }

    @Test
    mutating func `titles with a commute word come first, then the most frequent ones`() {
        scenario.add("Project work", on: .monday, at(8)..<at(12))
        scenario.add("Project work", on: .tuesday, at(8)..<at(12))
        scenario.add("Review", on: .tuesday, at(13)..<at(14))
        scenario.add("Office commute", on: .monday, at(7)..<at(8))
        let order = ["Office commute", "Project work", "Review"]
        #expect(evidence(for: .commute).map(\.option.title.text) == order)
        scenario.select("Review", in: .commute)
        #expect(evidence(for: .commute).map(\.option.title.text) == order)
    }

    @Test
    mutating func `a sick title for more weekdays comes first, others follow the alphabet`() {
        scenario.addAllDay("Fair", on: .monday ... .monday, in: Scenario.work)
        scenario.addAllDay("Sick", on: .tuesday ... .wednesday, in: Scenario.work)
        scenario.addAllDay("Move", on: .saturday ... .sunday, in: Scenario.work)
        scenario.select("Former title", in: .sickness)
        #expect(
            evidence(for: .sickness).map(\.option.title.text)
                == ["Sick", "Fair", "Former title", "Move"]
        )
    }

    @Test
    mutating func `events of other years change neither the figures nor the order`() {
        scenario.add("Walk", on: .monday, at(8)..<at(9))
        scenario.add("Walk", on: .tuesday, at(8)..<at(9))
        scenario.add("Ride", on: .wednesday, at(7)..<at(8))
        let expected = evidence(for: .commute)
        #expect(expected.map(\.timedCount) == [2, 1])
        for day in [Day.newYearsEve, Day(3, in: Month(1, of: 2_028)), .newYearsEve] {
            scenario.add("Ride", on: day, at(5)..<at(6))
        }
        #expect(evidence(for: .commute) == expected)
        scenario.add("Drive", on: .newYearsEve, at(5)..<at(6))
        let others = evidence(for: .commute)
        #expect(others.map(\.option.title.text) == ["Walk", "Ride", "Drive"])
        #expect(others.last?.timedCount == 0 && others.last?.usualStart == nil)
    }

    @Test
    mutating func `the first start is that of the first event in this year`() {
        scenario.add("Train", on: .newYearsEve, at(5)..<at(6))
        scenario.add("Train", on: .friday, at(6)..<at(7))
        scenario.add("Train", on: .monday, at(7)..<at(8))
        scenario.addAllDay("Sick", on: .newYearsEve ... .newYearsEve, in: Scenario.work)
        scenario.addAllDay("Sick", on: .tuesday ... .wednesday, in: Scenario.work)
        let midnight = scenario.clock.start(of: .monday)
        #expect(evidence(for: .commute).first?.firstStart == midnight + 7 * 3_600)
        let sick = evidence(for: .sickness).first
        #expect(sick?.firstStart == scenario.clock.start(of: .tuesday))
        scenario.select("Bus", in: .commute)
        #expect(evidence(for: .commute).last?.firstStart == nil)
    }

    @Test
    mutating func `days are those of this year, each one once and the first one first`() {
        scenario.addAllDay("Sick", on: .friday ... .sunday, in: Scenario.work)
        scenario.addAllDay("sick", on: .monday ... .monday, in: Scenario.work)
        scenario.addAllDay("Sick", on: .monday ... .monday, in: Scenario.work)
        scenario.addAllDay("Sick", on: .newYearsEve ... .newYearsEve, in: Scenario.work)
        let sick = evidence(for: .sickness).first
        #expect(sick?.days == [.monday, .friday, .saturday, .sunday])
        #expect(sick?.weekdays.count == 2 && sick?.usualStart == nil)
    }

    @Test
    mutating func `holidays come in the order of the year, those of other years last`() {
        let holidays = Scenario.holidays
        scenario.addAllDay("Reformation Day", on: .friday ... .friday, in: holidays)
        scenario.addAllDay("Boxing Day", on: .newYearsEve ... .newYearsEve, in: holidays)
        scenario.addAllDay("New Year", on: .newYear ... .newYear, in: holidays)
        scenario.addAllDay("Bank Holiday", on: .friday ... .friday, in: holidays)
        #expect(
            evidence(for: .holidays).map(\.option.title.text)
                == ["New Year", "Bank Holiday", "Reformation Day", "Boxing Day"]
        )
    }

    @Test
    mutating func `selected titles take each weekday off once`() {
        for title in ["Good Friday", "Karfreitag", "Carnival Monday"] {
            scenario.addAllDay(title, on: .friday ... .friday, in: Scenario.holidays)
        }
        scenario.addAllDay("Boxing Day", on: .saturday ... .saturday, in: Scenario.holidays)
        #expect(TitleEvidence.daysOff(by: evidence(for: .holidays)) == 0)
        for title in ["Good Friday", "Karfreitag", "Boxing Day"] {
            scenario.select(title, in: .holidays)
        }
        #expect(TitleEvidence.daysOff(by: evidence(for: .holidays)) == 1)
    }

    @Test
    mutating func `a selected title without events has no days and no start`() {
        scenario.select("Former title", in: .commute)
        let former = evidence(for: .commute).first
        #expect(former?.option.isSelected == true && former?.days.isEmpty == true)
        #expect(former?.usualStart == nil && former?.timedCount == 0)
    }
}
