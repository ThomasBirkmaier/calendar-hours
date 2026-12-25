import HoursCore
import Testing

@testable import HoursScreen

/// The rows of the weekly targets on 14 October 2026.
struct TargetRowTests {
    private var scenario = Scenario()

    private var starts: [String] { scenario.targets.rows.map(\.start) }
    /// The buttons of the last row.
    private var buttons: TargetRow.Buttons? { scenario.targets.rows.last?.buttons }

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
        #expect(buttons?.earlier.text == "One month earlier")
        #expect(buttons?.later.text == "One month later")
        #expect(buttons?.removal.text == "Remove the target from March 2026")
    }

    @Test
    func `the earliest target has no month and nothing that moves it or takes it away`() throws {
        let row = try #require(scenario.targets.rows.first)
        #expect(row.start == "At first" && row.hours.text == "40\u{202F}h")
        #expect(row.hours.spoken == "40 hours a week at first" && row.buttons == nil)
        #expect(row.hours.less.change != nil && row.hours.more.change != nil)
    }

    @Test
    mutating func `a target can move but not onto another one`() throws {
        let row = scenario.targets.rows.last?.id
        try scenario.apply(buttons?.earlier.change)
        #expect(starts == ["At first", "Feb 2026"] && scenario.targets.rows.last?.id == row)
        #expect(buttons?.earlier.change == nil)
        try scenario.apply(buttons?.later.change)
        try scenario.apply(buttons?.later.change)
        #expect(starts == ["At first", "Apr 2026"])
        #expect(scenario.targets.rows.map(\.hours.text) == ["40\u{202F}h", "36\u{202F}h"])
        try scenario.apply(scenario.targets.addition.change)
        for _ in 0..<6 { try scenario.apply(buttons?.earlier.change) }
        #expect(starts == ["At first", "Apr 2026", "May 2026"])
        #expect(scenario.targets.rows[1].buttons?.later.change == nil)
    }

    @Test
    mutating func `a new target starts after today and after all others`() throws {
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
