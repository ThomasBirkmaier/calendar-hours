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
        #expect(try week.difference == "−2.0")
    }

    @Test
    mutating func `[SR-b572f767c010/AK-yg3p] no difference has no sign`() throws {
        try scenario.setTarget(40, from: .january2027)
        scenario.addWork(on: [.friday])
        #expect(try week.difference == "0.0")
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
    mutating func `month and year show no difference`(unit: Period.Unit) throws {
        try scenario.setTarget(40, from: .january2027)
        #expect(try scenario.shows(unit, of: .monday).difference == nil)
    }

    @Test(arguments: [(-3, "0.0"), (-9, "−0.1"), (3, "+0.1")])
    func `half a tenth rounds up`(minutes: Int, text: String) {
        #expect(HoursFormat.english.signedHours(.seconds(minutes * 60)) == text)
    }
}
