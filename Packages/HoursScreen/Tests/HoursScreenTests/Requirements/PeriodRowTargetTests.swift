import HoursCore
import Testing

@testable import HoursScreen

/// The target hours of a month after the weekly target has changed.
struct PeriodRowTargetTests {
    private var scenario = Scenario()

    init() throws {
        scenario.today = Day(15, 3, 2_027)
        try scenario.setTarget(40, from: Month(1, of: 2_027))
    }

    /// Returns the target hours that a month of 2027 shows.
    private func target(_ month: Int) -> Slot<String> {
        scenario.row(.month, of: Day(1, month, 2_027)).hours.target
    }

    @Test
    mutating func `[SR-279b4275022b/AK-nfjq] a target from the next month on`() throws {
        try scenario.setTarget(32, from: Month(4, of: 2_027))
        #expect(target(4) == .known("140.8") && target(3) == .known("184"))
    }

    @Test
    mutating func `[SR-279b4275022b/AK-fq54] a target from the current month on`() throws {
        try scenario.setTarget(32, from: Month(3, of: 2_027))
        #expect(target(3) == .known("147.2"))
    }

    @Test
    mutating func `[SR-279b4275022b/AK-k959] a target from a past month on`() throws {
        try scenario.setTarget(32, from: Month(2, of: 2_027))
        #expect(target(2) == .known("128"))
    }

    @Test
    mutating func `[SR-d0bae7c1d078/AK-fsw4] a month keeps the target of its time`() throws {
        try scenario.setTarget(32, from: Month(3, of: 2_027))
        #expect(target(2) == .known("160"))
    }
}
