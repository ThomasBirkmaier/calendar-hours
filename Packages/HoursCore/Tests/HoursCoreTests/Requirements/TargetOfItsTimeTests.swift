import HoursCore
import Testing

@Suite("Evaluate each day with the weekly target of its time")
struct TargetOfItsTimeTests {
    private var scenario = Scenario()

    init() throws {
        try scenario.setTarget(40, from: .january2027)
    }

    @Test
    mutating func `[SR-d0bae7c1d078/AK-fsw4] a later target leaves the months before`() throws {
        try scenario.setTarget(32, from: .march2027)
        #expect(scenario.shows(.month, of: .init(1, in: .february2027)).target == "160.0")
    }

    @Test
    mutating func `[SR-d0bae7c1d078/AK-mmbr] a target applies from its first day`() throws {
        try scenario.setTarget(32, from: .march2027)
        #expect(scenario.shows(.week, of: .init(1, in: .march2027)).target == "32.0")
    }

    @Test
    mutating func `[SR-d0bae7c1d078/AK-bnq3] a week with a change mixes both targets`() throws {
        try scenario.setTarget(30, from: .april2027)
        #expect(scenario.shows(.week, of: .init(29, in: .march2027)).target == "36.0")
    }

    @Test
    func `[SR-d0bae7c1d078/AK-ts0m] days before the first target add nothing`() {
        #expect(scenario.shows(.week, of: .newYearsEve).target == "8.0")
    }

    @Test
    func `[SR-d0bae7c1d078/AK-fdcn] a week before the first target has no target`() {
        #expect(scenario.shows(.week, of: .init(21, in: .december2026)).target == nil)
    }
}
