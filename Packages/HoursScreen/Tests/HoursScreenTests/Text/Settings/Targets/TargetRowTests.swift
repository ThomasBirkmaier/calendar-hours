import HoursCore
import Testing

@testable import HoursScreen

/// The rows of the weekly targets on 14 October 2026.
struct TargetRowTests {
    private var scenario = Scenario()

    private var months: [String] { scenario.targets.rows.map(\.month) }

    init() throws {
        try scenario.setTarget(40)
        try scenario.setTarget(36, from: Month(3, of: 2_026))
    }

    @Test
    func `a row says its hours and its month`() throws {
        let row = try #require(scenario.targets.rows.last)
        #expect(row.month == "Mar 2026" && row.hours.text == "36\u{202F}h")
        #expect(row.hours.spoken == "36 hours a week from March 2026")
        let buttons = [row.hours.less, row.hours.more, row.earlier, row.later, row.removal]
        #expect(
            buttons.map(\.text) == [
                "Less", "More", "One month earlier", "One month later",
                "Remove the target from March 2026",
            ]
        )
    }

    @Test
    mutating func `a target can move but not onto another one`() throws {
        let row = scenario.targets.rows.last?.id
        try scenario.apply(scenario.targets.rows.last?.earlier.change)
        #expect(months == ["Jan 2026", "Feb 2026"] && scenario.targets.rows.last?.id == row)
        #expect(scenario.targets.rows.last?.earlier.change == nil)
        #expect(scenario.targets.rows.first?.later.change == nil)
        try scenario.apply(scenario.targets.rows.first?.earlier.change)
        try scenario.apply(scenario.targets.rows.last?.later.change)
        #expect(months == ["Dec 2025", "Mar 2026"])
        #expect(scenario.targets.rows.map(\.hours.text) == ["40\u{202F}h", "36\u{202F}h"])
    }

    @Test
    mutating func `a new target starts after today and after all others`() throws {
        #expect(scenario.targets.addition.text == "Add a change")
        try scenario.apply(scenario.targets.addition.change)
        try scenario.apply(scenario.targets.addition.change)
        #expect(months == ["Jan 2026", "Mar 2026", "Nov 2026", "Dec 2026"])
        #expect(scenario.targets.rows.last?.hours.text == "36\u{202F}h")
    }

    @Test
    mutating func `the first target applies from January and asks for 40 hours`() throws {
        scenario.settings = SettingsDocument()
        #expect(scenario.targets.rows.isEmpty)
        #expect(scenario.targets.addition.text == "Set a weekly target")
        try scenario.apply(scenario.targets.addition.change)
        #expect(months == ["Jan 2026"] && scenario.targets.rows.first?.hours.text == "40\u{202F}h")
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
