import HoursCore
import Testing

@testable import HoursScreen

/// What the person can do with the weekly targets, on 15 March 2027.
struct TargetsPageTests {
    private var scenario = Scenario()

    /// Each target as one reads it, such as “Apr 2027: 32 h”.
    private var rows: [String] {
        scenario.targets.rows.map { "\($0.start): \($0.hours.text)" }
    }

    init() {
        scenario.today = Day(15, 3, 2_027)
    }

    /// Holds a button of the last target for some steps.
    private mutating func hold(_ steps: Int) throws {
        let row = try #require(scenario.targets.rows.last)
        try scenario.apply(row.hours.stepped(by: steps, .british).change)
    }

    /// Adds 32 hours to the 40 hours from January and lets them apply earlier than offered.
    private mutating func change(monthsEarlier: Int) throws {
        try scenario.setTarget(40, from: Month(1, of: 2_027))
        try scenario.apply(scenario.targets.addition.change)
        try hold(-17)
        for _ in 0..<monthsEarlier {
            try scenario.apply(scenario.targets.rows.last?.move?.earlier.change)
        }
    }

    @Test
    mutating func `[SR-b330488915bd/AK-fwtv] [SR-c70b3ebf8bbf/AK-yns7] the first target is 40 h`()
        throws
    {
        // It is a Saturday, and most days of this week lie in December.
        scenario.today = Day(2, 1, 2_027)
        #expect(rows.isEmpty && scenario.targets.addition.text == "Set a weekly target")
        try scenario.apply(scenario.targets.addition.change)
        #expect(rows == ["At first: 40\u{202F}h"])
        #expect(scenario.week().hours.target == .known("40"))
        #expect(scenario.sentences.last { $0.contains("a week") } == "[40\u{202F}h] a week")
    }

    @Test
    mutating func `[SR-b330488915bd/AK-g9v6] the earliest target also applies before its month`()
        throws
    {
        try scenario.setTarget(40, from: Month(1, of: 2_027))
        #expect(scenario.targetHours(of: Month(12, of: 2_026)) == .known("184"))
        #expect(scenario.row(.year, of: Day(1, 7, 2_026)).hours.target == .known("2,088"))
    }

    @Test
    mutating func `[SR-279b4275022b/AK-rq2r] a target can change in a past year`() throws {
        scenario.today = Day(2, 1, 2_027)
        try scenario.apply(scenario.targets.addition.change)
        try scenario.apply(scenario.targets.addition.change)
        try hold(-17)
        for month in ["Jan 2027", "Dec 2026"] {
            try scenario.apply(scenario.targets.rows.last?.move?.earlier.change)
            #expect(rows == ["At first: 40\u{202F}h", "\(month): 32\u{202F}h"])
        }
        #expect(scenario.targetHours(of: Month(12, of: 2_026)) == .known("147.2"))
        #expect(scenario.targetHours(of: Month(11, of: 2_026)) == .known("168"))
    }

    @Test
    mutating func `[SR-279b4275022b/AK-nfjq] a target can change in the next month`() throws {
        try change(monthsEarlier: 0)
        #expect(rows == ["At first: 40\u{202F}h", "Apr 2027: 32\u{202F}h"])
        #expect(scenario.targetHours(of: Month(4, of: 2_027)) == .known("140.8"))
    }

    @Test
    mutating func `[SR-279b4275022b/AK-fq54] a target can change in this month`() throws {
        try change(monthsEarlier: 1)
        #expect(rows == ["At first: 40\u{202F}h", "Mar 2027: 32\u{202F}h"])
        #expect(scenario.targetHours(of: Month(3, of: 2_027)) == .known("147.2"))
    }

    @Test
    mutating func `[SR-279b4275022b/AK-k959] a target can change in a past month`() throws {
        try change(monthsEarlier: 2)
        #expect(rows == ["At first: 40\u{202F}h", "Feb 2027: 32\u{202F}h"])
        #expect(scenario.targetHours(of: Month(2, of: 2_027)) == .known("128"))
    }

    @Test
    mutating func `[SR-279b4275022b/AK-qzg5] another value replaces the first`() throws {
        let january = Month(1, of: 2_027)
        try scenario.setTarget(40, from: january)
        try hold(-17)
        #expect(rows == ["At first: 32\u{202F}h"])
        #expect(scenario.settings.weeklyTargets.byStartMonth == [january: .hours(32)])
    }

    @Test(arguments: [(0, -500), (168, 500)])
    mutating func `[SR-279b4275022b/AK-r468] a held figure stops at the limits`(
        hours: Int,
        steps: Int,
    ) throws {
        try scenario.apply(scenario.targets.addition.change)
        try hold(steps)
        #expect(rows == ["At first: \(hours)\u{202F}h"])
        let row = try #require(scenario.targets.rows.first)
        #expect((row.hours.less.change == nil) == (hours == 0))
        #expect((row.hours.more.change == nil) == (hours == 168))
        #expect(row.hours.stepped(by: steps, .british) == row.hours)
    }

    @Test(arguments: [-1, 169])
    mutating func `[SR-279b4275022b/AK-mxyz] a value beyond the limits changes nothing`(
        hours: Int
    ) throws {
        let january = Month(1, of: 2_027)
        try scenario.setTarget(40, from: january)
        #expect(throws: WeeklyTargetError.notAllowed) {
            try scenario.apply(.target(TargetChange(target: .hours(hours), month: january)))
        }
        #expect(rows == ["At first: 40\u{202F}h"])
    }

    @Test
    mutating func `[SR-279b4275022b/AK-srwy] a target can have tenths of an hour`() throws {
        scenario.today = Day(13, 1, 2_027)
        try scenario.apply(scenario.targets.addition.change)
        for _ in 0..<15 { try scenario.apply(scenario.targets.rows.first?.hours.less.change) }
        #expect(rows == ["At first: 38.5\u{202F}h"])
        scenario.addAllDay("Hiking", on: scenario.today...scenario.today)
        #expect(scenario.week().hours.target == .known("30.8"))
    }
}
