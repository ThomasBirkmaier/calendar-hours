import HoursCore
import Testing

@testable import HoursScreen

struct HoursLineTests {
    private var scenario = Scenario()
    private let end = 0.94

    /// Returns the line of the month of today.
    private var line: HoursLine? { scenario.row(.month).line }

    init() throws {
        scenario.today = Day(1, 2, 2_027)
        try scenario.setTarget(40)
    }

    @Test
    mutating func `the hours fill the line as far as they fill the target`() throws {
        scenario.addWork(lasting: at(20), on: [scenario.today, scenario.today.advanced(by: 1)])
        let month = try #require(line)
        #expect(month.target == end && abs(month.filled - end / 4) < 1e-9)
    }

    @Test
    mutating func `hours over the target reach beyond it until the line is full`() throws {
        scenario.addWork(lasting: at(20), on: scenario.today.month.days.prefix(8))
        #expect(try #require(line).filled == end)
        scenario.addWork(lasting: at(3), on: [Day(20, 2, 2_027)])
        let filled = try #require(line).filled
        #expect(filled > end && filled < 1)
        scenario.addWork(lasting: at(20), on: scenario.today.month.days.suffix(8))
        #expect(line?.filled == 1)
    }

    @Test
    mutating func `without a target the line shows only whether there are hours`() {
        scenario.settings = Scenario().settings
        #expect(line == HoursLine(filled: 0, target: nil))
        scenario.addWork(lasting: at(1), on: [scenario.today])
        #expect(line == HoursLine(filled: end, target: nil))
    }

    @Test
    mutating func `a month that is off as a whole has no end to reach`() {
        scenario.addAllDay("Hiking", on: scenario.today.month.days)
        #expect(line == HoursLine(filled: 0, target: nil))
        #expect(scenario.row(.month).hours.text == "Off")
        #expect(scenario.row(.month).upToToday == nil)
        scenario.addWork(lasting: at(1), on: [scenario.today])
        #expect(line == HoursLine(filled: end, target: nil))
        #expect(scenario.row(.month).hours.behindActual == "/ 0")
    }
}
