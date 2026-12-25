import Foundation
import HoursCore
import Testing

@testable import HoursScreen

struct EventBlockTests {
    private var scenario = Scenario()
    private let monday = Day(12, 10, 2_026)

    /// Returns the blocks of work on a day.
    private func blocks(on day: Day? = nil) -> [EventBlock] {
        let shown = day ?? monday
        return scenario.times(of: shown)?.days.first { $0.day == shown }?.blocks ?? []
    }

    @Test
    mutating func `events with a break between them are blocks of their own`() {
        scenario.add("Focus", on: monday, at(8, 30)..<at(12))
        scenario.add("Review", on: monday, at(12, 3)..<at(14))
        #expect(blocks().map(\.times) == [8.5...12, 12.05...14])
        #expect(blocks().map(\.hours) == [3.5, 1.95])
        #expect(blocks().map(\.names) == [[["Focus"]], [["Review"]]])
    }

    @Test
    mutating func `events that touch or overlap are one block, whose name counts the others`() {
        scenario.add("Focus time", on: monday, at(9)..<at(11))
        scenario.add("Call", on: monday, at(10)..<at(10, 30))
        scenario.add("Review", on: monday, at(11)..<at(12))
        #expect(blocks().map(\.times) == [9...12])
        #expect(blocks().map(\.hours) == [3])
        #expect(
            blocks().map(\.names) == [[["Focus time +2", "Focus time"], ["Focus +2", "Focus"]]]
        )
    }

    @Test
    mutating func `an event without a duration is no block`() {
        scenario.add("Reminder", on: monday, at(9)..<at(9))
        #expect(blocks().isEmpty && scenario.times()?.days.first?.noEvents.isEmpty == true)
    }

    @Test
    mutating func `a night is cut at midnight`() {
        scenario.add("Release", on: monday, at(22)..<at(30))
        #expect(blocks().map(\.times) == [22...24])
        #expect(blocks(on: monday.advanced(by: 1)).map(\.times) == [0...6])
        #expect(blocks(on: monday.advanced(by: 2)).isEmpty)
    }

    @Test
    mutating func `a day can be full from midnight to midnight`() {
        scenario.add("On call", on: monday, at(0)..<at(24))
        scenario.add("Focus", on: monday, at(8)..<at(9))
        #expect(blocks().map(\.times) == [0...24] && blocks().map(\.hours) == [24])
    }

    @Test
    mutating func `a commute is no block of work`() {
        scenario.addCommute(on: monday)
        scenario.add("Focus", on: monday, at(8)..<at(9))
        let day = scenario.times()?.days.first
        #expect(day?.blocks.map(\.times) == [8...9] && day?.commutes == [7.25...8])
    }

    /// In the night to this Sunday the hour from 2:00 to 3:00 comes twice.
    @Test
    mutating func `the hour that comes twice is drawn once and counts twice`() throws {
        scenario.clock = DayClock(timeZone: try #require(TimeZone(identifier: "Europe/Berlin")))
        let sunday = Day(25, 10, 2_026)
        scenario.add("First", on: sunday, at(1)..<at(2, 45))
        // An hour and a quarter later it is a quarter past two again.
        scenario.add("Second", on: sunday, at(3, 15)..<at(4))
        scenario.add("Third", on: sunday, at(12)..<at(13))
        #expect(blocks(on: sunday).map(\.times) == [1...2.75, 2.75...3, 11...12])
        #expect(blocks(on: sunday).map(\.hours) == [1.75, 0.75, 1])
        #expect(scenario.times(of: sunday)?.days.last?.entry.hours == 3.5)
    }

    /// In the night to this Sunday the clocks go from 2:00 to 3:00.
    @Test
    mutating func `an hour that is left out takes a place but does not count`() throws {
        scenario.clock = DayClock(timeZone: try #require(TimeZone(identifier: "Europe/Berlin")))
        scenario.today = Day(29, 3, 2_026)
        scenario.add("Night", on: scenario.today, at(0)..<at(23))
        #expect(blocks(on: scenario.today).map(\.times) == [0...24])
        #expect(blocks(on: scenario.today).map(\.hours) == [23])
    }

    @Test(arguments: [
        ("Focus", ["Focus"]), ("Project meeting", ["Project meeting", "Project"]),
        ("The new plan", ["The new plan"]),
        ("1:1 with the team", ["1:1 with the team", "1:1 with"]),
        ("  Two   words  ", ["Two words"]), ("A b c", ["A b c"]), ("", [""]),
    ])
    func `a short title ends with its first word that says something`(
        title: String,
        forms: [String],
    ) {
        #expect(EventBlock.shortened(title) == forms)
    }
}
