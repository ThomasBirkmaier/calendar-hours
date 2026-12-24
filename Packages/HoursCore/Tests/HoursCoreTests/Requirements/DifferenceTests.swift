import Foundation
import HoursCore
import Testing

@Suite("Show the difference between actual and target hours")
struct DifferenceTests {
    private var scenario = Scenario()

    private var week: ReportText {
        get throws { try scenario.shows(.week, of: .monday) }
    }

    init() {
        scenario.addWork(on: .monday ... .thursday)
    }

    @Test
    mutating func `[SR-b572f767c010/AK-y47q] missing hours have a minus sign`() throws {
        try scenario.setTarget(40, from: .january2027)
        scenario.add("Project", on: .friday, at(8)..<at(14))
        #expect(try week.difference == "−2")
    }

    @Test
    mutating func `[SR-b572f767c010/AK-yg3p] no difference has no sign`() throws {
        try scenario.setTarget(40, from: .january2027)
        scenario.addWork(on: [.friday])
        #expect(try week.difference == "0")
    }

    @Test
    mutating func `[SR-b572f767c010/AK-gj0m] additional hours have a plus sign`() throws {
        try scenario.setTarget(40, from: .january2027)
        scenario.add("Project", on: .friday, at(8)..<at(17, 30))
        #expect(try week.difference == "+1.5")
    }

    @Test
    func `[SR-b572f767c010/AK-hgcx] without a target there is no difference`() throws {
        #expect(try week.difference == nil)
    }

    @Test(arguments: [Period.Unit.month, .year])
    mutating func `[SR-b572f767c010/AK-kxtc] month and year show no difference`(
        unit: Period.Unit
    ) throws {
        try scenario.setTarget(40, from: .january2027)
        #expect(try scenario.shows(unit, of: .monday).difference == nil)
    }

    @Test
    mutating func `[SR-b572f767c010/AK-c6c2] the difference fits the numbers as shown`() throws {
        try scenario.setTarget(40, from: .january2027)
        scenario.events = []
        scenario.add("Project", on: .monday, 0..<at(22, 15))
        #expect(try week.actual == "22.3")
        #expect(try week.difference == "−17.7")
    }

    @Test
    mutating func `[SR-b572f767c010/AK-kmkg] both sides of the difference are rounded`() throws {
        try scenario.settings.setTarget(.seconds(144_360), from: .january2027, at: .now)
        scenario.addAllDay("Away", on: .wednesday ... .wednesday)
        scenario.events.removeAll { $0.calendar == Scenario.work }
        scenario.add("Project", on: .monday, 0..<at(20))
        scenario.add("Project", on: .tuesday, 0..<at(12, 2))
        #expect(try week.actual == "32")
        #expect(try week.target == "32.1")
        #expect(try week.difference == "−0.1")
    }

    @Test
    func `the difference can also be said in words`() {
        let format = HoursFormat.english
        #expect(format.shownDifference(.seconds(115_320), .seconds(115_560)) == .seconds(-360))
        #expect(format.shownDifference(.seconds(5_400), .zero) == .seconds(5_400))
        #expect(format.shownDifference(.seconds(100), .zero) == .zero)
    }

    @Test(arguments: [(2, "0"), (3, "+0.1"), (-3, "0"), (-4, "−0.1")])
    func `half a tenth rounds up`(minutes: Int, text: String) {
        #expect(HoursFormat.english.difference(.seconds(minutes * 60), .zero) == text)
    }
}
