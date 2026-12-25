import HoursCore
import Testing

@testable import HoursScreen

/// What the person can do with the on-site goal.
struct GoalPageTests {
    private var scenario = Scenario()

    @Test
    mutating func `[SR-04466dd7c5a1/AK-vf8w] the goal is switched on`() throws {
        #expect(scenario.goal.title == "Days on site" && scenario.goal.goal == nil)
        #expect(scenario.goal.toggle.text == "Goal on site")
        try scenario.apply(scenario.goal.toggle.change)
        #expect(scenario.goal.goal?.text == "60\u{202F}%")
        #expect(scenario.goal.goal?.spoken == "60 percent a month")
        #expect(scenario.settings.onSiteGoal?.percent == 60)
    }

    @Test
    mutating func `a second tap on the switch removes the goal`() throws {
        try scenario.apply(scenario.goal.toggle.change)
        try scenario.apply(scenario.goal.toggle.change)
        #expect(scenario.goal.goal == nil && scenario.settings.onSiteGoal == nil)
    }

    @Test(arguments: [(-50, 1), (50, 100)])
    mutating func `[SR-04466dd7c5a1/AK-ccwp] a held goal stops at the limits`(
        steps: Int,
        percent: Int,
    ) throws {
        try scenario.apply(scenario.goal.toggle.change)
        let held = try #require(scenario.goal.goal).stepped(by: steps, .british)
        #expect(held.text == "\(percent)\u{202F}%")
        try scenario.apply(held.change)
        #expect(scenario.settings.onSiteGoal?.percent == percent)
        #expect((scenario.goal.goal?.less.change == nil) == (percent == 1))
        #expect((scenario.goal.goal?.more.change == nil) == (percent == 100))
    }

    @Test
    mutating func `a held goal goes by five percent after ten steps`() throws {
        try scenario.apply(scenario.goal.toggle.change)
        let goal = try #require(scenario.goal.goal)
        let held = [10, 11, 12, -10, -11, -12].map { goal.stepped(by: $0, .british).text }
        #expect(held == ["70", "75", "80", "50", "45", "40"].map { "\($0)\u{202F}%" })
    }

    @Test
    mutating func `[SR-04466dd7c5a1/AK-v412] no step leads beyond the limits`() throws {
        try scenario.apply(scenario.goal.toggle.change)
        let goal = try #require(scenario.goal.goal)
        let reached = Set((-200...200).map { goal.stepped(by: $0, .british).change })
        #expect(reached.isSubset(of: (1...100).map { .goal(OnSiteGoal(percent: $0)) }))
        #expect(!reached.contains(.goal(nil)) && scenario.settings.onSiteGoal?.percent == 60)
    }
}
