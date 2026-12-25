import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// What the app remembers while it runs, so that something removed can come back.
struct SettingsMemoryTests {
    private var scenario = Scenario()
    private let march = Month(3, of: 2_026)

    private var rows: [String] {
        scenario.targets.rows.map { "\($0.month): \($0.hours.text)" }
    }

    init() throws {
        try scenario.setTarget(40)
        try scenario.setTarget(36, from: march)
    }

    /// Returns the button below the targets some seconds after the last tap.
    private func button(after seconds: Double) -> TapText {
        let shown = scenario.shown(on: .on(scenario.today), at: start + seconds)
        return TargetsPage(shown, scenario.facts, .british).addition
    }

    @Test
    mutating func `[SR-cd9996d11564/AK-rf4q] [SR-cd9996d11564/AK-zg6r] a target can come back`()
        throws
    {
        let rowsBefore = scenario.targets.rows
        #expect(scenario.memory.undoEnds == nil && button(after: 0).text == "Add a change")
        try scenario.apply(rowsBefore.last?.removal.change)
        #expect(rows == ["Jan 2026: 40\u{202F}h"])
        #expect(scenario.memory.undoEnds == start + 5 && button(after: 4.9).text == "Undo")
        #expect(button(after: 5).text == "Add a change")
        try scenario.apply(button(after: 4.9).change)
        #expect(scenario.targets.rows == rowsBefore && button(after: 4.9).text == "Add a change")
    }

    @Test
    mutating func `[SR-cd9996d11564/AK-n8vw] a target that has been set meanwhile stays`() throws {
        try scenario.apply(scenario.targets.rows.last?.removal.change)
        try scenario.setTarget(32, from: march)
        #expect(button(after: 1).text == "Add a change")
    }

    @Test
    mutating func `a target that is back does not come back once more when it moves on`() throws {
        try scenario.apply(scenario.targets.rows.last?.removal.change)
        try scenario.apply(button(after: 1).change)
        try scenario.apply(scenario.targets.rows.last?.later.change)
        #expect(rows == ["Jan 2026: 40\u{202F}h", "Apr 2026: 36\u{202F}h"])
        #expect(button(after: 2).text == "Add a change" && scenario.memory.undoEnds == nil)
        // One that is removed after it can come back.
        try scenario.apply(scenario.targets.rows.last?.removal.change)
        #expect(button(after: 3).text == "Undo")
    }

    @Test
    mutating func `another step leaves the removed target to be brought back`() throws {
        try scenario.apply(scenario.targets.rows.last?.removal.change)
        try scenario.apply(scenario.targets.rows.first?.hours.more.change)
        #expect(button(after: 1).text == "Undo")
    }

    @Test
    mutating func `the only target can come back as well, but none that has moved`() throws {
        scenario.settings = SettingsDocument()
        try scenario.setTarget(40)
        try scenario.apply(scenario.targets.rows.last?.later.change)
        #expect(scenario.memory.undoEnds == nil)
        try scenario.apply(scenario.targets.rows.last?.removal.change)
        #expect(rows.isEmpty && button(after: 1).text == "Undo")
        #expect(button(after: 6).text == "Set a weekly target")
    }

    @Test
    mutating func `[SR-847d79aebf19/AK-dwwr] a goal that is switched off comes back`() throws {
        scenario.setGoal(45)
        try scenario.apply(scenario.goal.toggle.change)
        #expect(scenario.goal.goal == nil)
        try scenario.apply(scenario.goal.toggle.change)
        #expect(scenario.goal.goal?.text == "45\u{202F}%")
    }
}
