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
        #expect(try scenario.shows(.month, of: .init(1, in: .february2027)).target == "160")
    }

    @Test
    mutating func `[SR-d0bae7c1d078/AK-mmbr] a target applies from its first day`() throws {
        try scenario.setTarget(32, from: .march2027)
        #expect(try scenario.shows(.week, of: .init(1, in: .march2027)).target == "32")
    }

    @Test
    mutating func `[SR-d0bae7c1d078/AK-bnq3] a week with a change mixes both targets`() throws {
        try scenario.setTarget(30, from: .april2027)
        #expect(try scenario.shows(.week, of: .init(29, in: .march2027)).target == "36")
    }

    @Test
    mutating func `[SR-b330488915bd/AK-g9v6] the earliest target also applies before its month`()
        throws
    {
        try scenario.setTarget(32, from: .march2027)
        #expect(try scenario.shows(.week, of: .newYearsEve).target == "40")
        #expect(try scenario.shows(.month, of: .newYearsEve).target == "184")
    }

    @Test
    func `[SR-1f5b1473ecb8/AK-wkrh] without a target a week has neither target nor difference`()
        throws
    {
        let week = try Scenario().shows(.week, of: .init(21, in: .december2026))
        #expect(week.target == nil && week.difference == nil)
    }
}
