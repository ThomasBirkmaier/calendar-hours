import Foundation
import HoursCore
import Testing

@Suite("Set the weekly target from the first day of a month")
struct SetTargetTests {
    private var scenario = Scenario()

    init() throws {
        try scenario.setTarget(40, from: .january2027)
    }

    @Test
    mutating func `[SR-279b4275022b/AK-nfjq] a target can start in a coming month`() throws {
        try scenario.setTarget(32, from: .april2027)
        #expect(try scenario.shows(.month, of: Month.april2027.first).target == "140.8")
    }

    @Test
    mutating func `[SR-279b4275022b/AK-fq54] a target can start in the current month`() throws {
        try scenario.setTarget(32, from: .march2027)
        #expect(try scenario.shows(.month, of: Month.march2027.first).target == "147.2")
    }

    @Test
    mutating func `[SR-279b4275022b/AK-k959] a target can start in a past month`() throws {
        try scenario.setTarget(32, from: .february2027)
        #expect(try scenario.shows(.month, of: Month.february2027.first).target == "128.0")
    }

    @Test
    mutating func `[SR-279b4275022b/AK-qzg5] a second target for a month replaces the first`()
        throws
    {
        try scenario.setTarget(32, from: .january2027)
        #expect(try scenario.shows(.week, of: .monday).target == "32.0")
        #expect(scenario.settings.weeklyTargets.byStartMonth == [.january2027: .hours(32)])
    }

    @Test(arguments: [0, 168])
    mutating func `[SR-279b4275022b/AK-r468] the limits are allowed`(hours: Int) throws {
        try scenario.setTarget(hours, from: .january2027)
        #expect(scenario.rules.targets.target(on: .monday) == .hours(hours))
    }

    @Test(arguments: [-1, 169])
    mutating func `a value beyond the limits is refused`(hours: Int) throws {
        #expect(throws: WeeklyTargetError.outsideAllowedRange) {
            try scenario.setTarget(hours, from: .january2027)
        }
        #expect(try scenario.shows(.week, of: .monday).target == "40.0")
    }

    @Test
    mutating func `without a removed target the one before applies longer`() throws {
        try scenario.setTarget(32, from: .march2027)
        scenario.settings.removeTarget(from: .march2027, at: .now)
        #expect(try scenario.shows(.week, of: .init(1, in: .march2027)).target == "40.0")
    }
}
