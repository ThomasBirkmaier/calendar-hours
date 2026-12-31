import HoursCore
import Testing

@testable import HoursScreen

/// The rows of the weekly targets on 14 October 2026.
struct TargetRowTests {
    private var scenario = Scenario()

    private var starts: [String] { scenario.targets.rows.map(\.start) }
    /// What moves the last target.
    private var move: TargetRow.Move? { scenario.targets.rows.last?.move }

    init() throws {
        try scenario.setTarget(40)
        try scenario.setTarget(36, from: Month(3, of: 2_026))
    }

    @Test
    func `a row says its hours and its month`() throws {
        let row = try #require(scenario.targets.rows.last)
        #expect(row.start == "Mar 2026" && row.hours.text == "36\u{202F}h")
        #expect(row.hours.spoken == "36 hours a week from March 2026")
        #expect([row.hours.less, row.hours.more].map(\.text) == ["Less", "More"])
        #expect(row.move?.earlier.text == "One month earlier")
        #expect(row.move?.later.text == "One month later")
        #expect(row.removal?.text == "Remove the target from March 2026")
    }

    @Test
    func `[SR-47c34919e8f1/AK-cwbh] the earliest of several targets neither moves nor goes`()
        throws
    {
        let row = try #require(scenario.targets.rows.first)
        #expect(row.start == "At first" && row.hours.text == "40\u{202F}h")
        #expect(row.hours.spoken == "40 hours a week at first")
        #expect(row.move == nil && row.removal == nil)
        #expect(row.hours.less.change != nil && row.hours.more.change != nil)
    }

    @Test
    mutating func `[SR-47c34919e8f1/AK-g39k] a later target can go, and the one before stays`()
        throws
    {
        #expect(scenario.targetHours(of: Month(3, of: 2_026)) == .known("158.4"))
        try scenario.apply(scenario.targets.rows.last?.removal?.change)
        #expect(starts == ["At first"])
        #expect(scenario.targetHours(of: Month(3, of: 2_026)) == .known("176"))
    }

    @Test
    mutating func `[SR-47c34919e8f1/AK-dhb0] [SR-b330488915bd/AK-hjnq] the only one only goes`()
        throws
    {
        try scenario.apply(scenario.targets.rows.last?.removal?.change)
        let row = try #require(scenario.targets.rows.first)
        #expect(row.start == "At first" && row.hours.text == "40\u{202F}h" && row.move == nil)
        let removal = try #require(row.removal)
        #expect(removal.text == "Remove the weekly target")
        try scenario.apply(removal.change)
        #expect(scenario.targets.rows.isEmpty && scenario.week().hours.target == .nothing)
        #expect(scenario.sentences.last { $0.contains("target") } == "[No weekly target]")
    }

    @Test
    mutating func `a target can move but not onto another one`() throws {
        let row = scenario.targets.rows.last?.id
        try scenario.apply(move?.earlier.change)
        #expect(starts == ["At first", "Feb 2026"] && scenario.targets.rows.last?.id == row)
        try scenario.apply(move?.later.change)
        try scenario.apply(move?.later.change)
        #expect(starts == ["At first", "Apr 2026"])
        #expect(scenario.targets.rows.map(\.hours.text) == ["40\u{202F}h", "36\u{202F}h"])
        try scenario.apply(scenario.targets.addition.change)
        for _ in 0..<6 { try scenario.apply(move?.earlier.change) }
        #expect(starts == ["At first", "Apr 2026", "May 2026"])
        #expect(move?.earlier.change == nil && move?.later.change != nil)
        #expect(scenario.targets.rows[1].move?.later.change == nil)
    }

    @Test
    mutating func `the earliest target gives way to a change in any past month`() throws {
        for _ in 0..<4 { try scenario.apply(move?.earlier.change) }
        #expect(starts == ["At first", "Nov 2025"])
        #expect(scenario.targets.rows.map(\.hours.text) == ["40\u{202F}h", "36\u{202F}h"])
        #expect(scenario.targetHours(of: Month(10, of: 2_025)) == .known("184"))
        #expect(scenario.targetHours(of: Month(11, of: 2_025)) == .known("144"))
        // The way back leaves the earliest target as it is.
        try scenario.apply(move?.later.change)
        #expect(starts == ["At first", "Dec 2025"] && scenario.targets.rows.count == 2)
    }

    @Test
    mutating func `[SR-c70b3ebf8bbf/AK-vj4s] [SR-c70b3ebf8bbf/AK-gp9k] a new one starts after all`()
        throws
    {
        #expect(scenario.targets.addition.text == "Add a change")
        try scenario.apply(scenario.targets.addition.change)
        try scenario.apply(scenario.targets.addition.change)
        #expect(starts == ["At first", "Mar 2026", "Nov 2026", "Dec 2026"])
        #expect(scenario.targets.rows.last?.hours.text == "36\u{202F}h")
    }

    @Test
    func `a button that is held on goes from one whole hour to the next`() throws {
        let hours = try #require(scenario.targets.rows.last).hours
        let held = [10, 11, 13, -10, -11].map { hours.stepped(by: $0, .british).text }
        #expect(held == ["37", "38", "40", "35", "34"].map { "\($0)\u{202F}h" })
        let fraction = hours.stepped(by: 5, .british)
        #expect(fraction.stepped(by: 11, .british).text == "38\u{202F}h")
    }

    @Test
    func `a held figure can be read and set`() throws {
        let hours = try #require(scenario.targets.rows.last).hours.stepped(by: 7, .british)
        #expect(hours.text == "36.7\u{202F}h")
        #expect(hours.spoken == "36.7 hours a week from March 2026")
        var held = scenario
        try held.apply(hours.change)
        #expect(held.targets.rows.last?.hours == hours)
    }
}
