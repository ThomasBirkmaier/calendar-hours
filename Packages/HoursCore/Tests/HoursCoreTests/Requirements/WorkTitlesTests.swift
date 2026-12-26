import Foundation
import HoursCore
import Testing

@Suite("Show the hours of each title of work")
struct WorkTitlesTests {
    private var scenario = Scenario()

    /// The titles of work in January 2027.
    private var january: [String] {
        scenario.titles(of: nil, in: .month)
    }

    @Test
    mutating func `[SR-f27c6a7804ae/AK-k313] all work calendars count together`() throws {
        scenario.calendars.append(Scenario.household)
        scenario.assign(.work, to: Scenario.household)
        scenario.add("Project North", on: .monday, at(8)..<at(12))
        scenario.add("project north", on: .monday, at(10)..<at(13), in: Scenario.household)
        #expect(january == ["Project North 5: 11, 11"])
        #expect(try scenario.shows(.month, of: .monday).actual == "5")
    }

    @Test
    mutating func `[SR-f27c6a7804ae/AK-rj2j] a commute is none of them`() throws {
        scenario.assign(.commute, to: Scenario.commute)
        scenario.add("Train", on: .monday, at(7, 15)..<at(8), in: Scenario.commute)
        scenario.add("Focus", on: .monday, at(8)..<at(12))
        scenario.add("Focus", on: .monday, at(14)..<at(16))
        #expect(january == ["Focus 6: 11, 11"])
        #expect(try scenario.shows(.month, of: .monday).actual == "6")
    }

    @Test
    mutating func `[SR-fa15447615b1/AK-wty5] there are none while a work calendar is missing`() {
        scenario.addWork(on: [.monday])
        #expect(january == ["Project 8: 11"])
        scenario.assign(.work, to: Scenario.household)
        #expect(january.isEmpty)
    }

    @Test
    mutating func `[SR-f27c6a7804ae/AK-n9sm] a missing commute calendar leaves them`() {
        scenario.assign(.commute, to: Scenario.commute)
        scenario.addWork(on: [.monday])
        scenario.removeCalendar(Scenario.commute)
        #expect(january == ["Project 8: 11"])
    }

    @Test
    mutating func `a missing vacation calendar leaves them`() {
        scenario.addWork(on: [.monday])
        scenario.removeCalendar(Scenario.vacation)
        #expect(january == ["Project 8: 11"])
    }

    @Test
    mutating func `[SR-f27c6a7804ae/AK-h8rq] a month without work has none`() throws {
        scenario.addWork(on: [.monday])
        scenario.addAllDay("Trade fair", on: Month.february2027.days, in: Scenario.work)
        let february = Month.february2027.first
        #expect(scenario.titles(of: nil, in: .month, with: february).isEmpty)
        #expect(try scenario.shows(.month, of: february).actual == "0")
    }

    @Test
    mutating func `[SR-eb5ae3eec25f/AK-nbvb] a title of work has its events with their times`() {
        let february = Period(.month, containing: Month.february2027.first)
        let second = february.days.lowerBound.advanced(by: 1)
        scenario.add("Focus", on: second, at(8)..<at(12))
        scenario.add("Review", on: second.advanced(by: 1), at(8)..<at(9))
        let titles = scenario.evaluation(of: february.days).titles(of: nil, in: february)
        let start = scenario.clock.start(of: second)
        #expect(titles.map(\.title.text) == ["Focus", "Review"])
        #expect(titles.first?.events.map(\.time.start) == [start + 8 * 3_600])
        #expect(titles.first?.events.map(\.time.end) == [start + 12 * 3_600])
    }
}
