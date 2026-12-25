import HoursCore
import Testing

@testable import HoursScreen

/// The line of the week as long as nothing is open.
struct DayLineTests {
    private var scenario = Scenario()
    private let monday = Day(12, 10, 2_026)
    /// How wide an hour is in the line on a usual phone.
    private let hour = (440 - 20 - 86 - 28 - 20) / 42.4

    private var drawing: WeekDrawing { scenario.drawing() }
    private var level: Double { Room.usual.rest.line }

    init() throws {
        try scenario.setTarget(36)
    }

    @Test
    mutating func `each day is a block as long as its hours, filled on site and outlined at home`()
    {
        scenario.addOrdinaryDays(monday...monday.advanced(by: 4))
        let blocks = drawing.blocks
        var left = 20.0
        for (block, hours) in zip(blocks, [8.5, 7.5, 8, 7.25, 6.25]) {
            #expect(abs(block.left - left - 1.25) < 0.34 && block.height == 22)
            #expect(abs(block.width - hours * hour + 2.5) < 0.67)
            left += hours * hour
        }
        #expect(blocks.count == 5)
        let filled = drawing.marks.filter { $0.tone == .site }
        #expect(filled.count == 3 && filled.allSatisfy { $0.outline == nil })
        let outlined = drawing.marks.filter { $0.tone == .home }
        #expect(outlined.count == 2 && outlined.allSatisfy { ($0.outline ?? 0) > 0 })
        #expect(drawing.labels.map(\.text) == ["M", "T", "W", "T", "F"])
        #expect(drawing.labels.map(\.mark.tone) == [.ink, .siteText, .siteText, .siteText, .ink])
        #expect(drawing.rows.isEmpty && drawing.note == nil)
    }

    @Test
    mutating func `a day too short for its letter has none, and a letter is never pale`() {
        // A letter is 7.8 wide, and 3 stay free on both sides of it.
        for minutes in stride(from: 110, through: 170, by: 5) {
            scenario.events = []
            scenario.add("Call", on: monday, at(8)..<(at(8) + minutes))
            let letters = drawing.labels.map(\.mark.opacity)
            #expect(letters == (Double(minutes) / 60 * hour >= 16.3 ? [1] : []))
        }
    }

    @Test
    mutating func `days of a few minutes are seen side by side`() throws {
        for day in 0..<5 {
            scenario.add("Call", on: monday.advanced(by: day), at(8)..<at(8, day + 1))
        }
        scenario.addAllDay("Hiking", on: monday.advanced(by: 4)...monday.advanced(by: 4))
        let blocks = drawing.blocks
        #expect(blocks.count == 5 && blocks.allSatisfy { abs($0.width - 2) < 0.34 })
        #expect(zip(blocks, blocks.dropFirst()).allSatisfy { $1.left - $0.right > 2 })
        // What stands behind them makes room as well.
        try scenario.setTarget(0)
        #expect(try #require(drawing.marks.compactMap(\.dot?.left).first) > blocks[4].right + 5)
    }

    @Test
    mutating func `a thin rest leads up to the target between its two marks`() {
        let whole = drawing.marks.first { $0.tone == .rail }?.line.map(\.left) ?? []
        #expect(
            abs((whole.first ?? 0) - 21) < 0.34 && abs((whole.last ?? 0) - 20 - 36 * hour) < 0.34
        )
        scenario.addOrdinaryDays(monday...monday.advanced(by: 1))
        let end = 20 + 16 * hour
        let rest = drawing.marks.first { $0.tone == .rail }?.line.map(\.left) ?? []
        #expect(abs((rest.first ?? 0) - end - 4) < 0.34)
        let notches = drawing.marks.filter { $0.tone == .ink && !$0.line.isEmpty }
        #expect(notches.count == 2)
        for notch in notches {
            #expect(abs(notch.line[0].left - 20 - 36 * hour) < 0.34)
            let away = notch.line.map { abs($0.top - level) }
            #expect(abs(away[0] - 13.5) < 0.67 && abs(away[1] - 18.5) < 0.67)
        }
        // At the target the rest is gone and the marks stay.
        scenario.addOrdinaryDays(monday.advanced(by: 2)...monday.advanced(by: 4))
        #expect(!drawing.marks.contains { $0.tone == .rail })
        #expect(drawing.marks.count { $0.tone == .ink && !$0.line.isEmpty } == 2)
    }

    @Test
    mutating func `the rest up to the target is there as a line or not at all`() {
        for minutes in stride(from: 0, through: 120, by: 5) {
            scenario.events = []
            scenario.add("Focus", on: monday, at(0)..<at(24))
            scenario.add("Focus", on: monday.advanced(by: 1), at(0)..<(at(12) - minutes))
            let rests = drawing.marks.filter { $0.tone == .rail }.map(\.opacity)
            #expect(rests == (Double(minutes) / 60 * hour >= 7 ? [1] : []))
        }
    }

    @Test(arguments: [(36, 7.2), (20, 4), (0, 8)])
    mutating func `a week off has no target, and its dots stand a day of it apart`(
        target: Int,
        day: Double,
    ) throws {
        try scenario.setTarget(target)
        scenario.addAllDay("Hiking", on: monday...monday.advanced(by: 4))
        let dots = drawing.marks
        #expect(dots.count == 5 && dots.allSatisfy { $0.tone == .soft && $0.opacity == 1 })
        let lefts = dots.compactMap(\.dot?.left)
        #expect(abs((lefts.first ?? 0) - 20 - day / 2 * hour) < 0.001)
        #expect(zip(lefts, lefts.dropFirst()).allSatisfy { abs($1 - $0 - day * hour) < 0.001 })
    }

    @Test
    mutating func `a long week pushes the dots together but not over the end of the hours`() {
        for day in 0..<4 {
            scenario.add("Focus", on: monday.advanced(by: day), at(8)..<at(17, 30))
        }
        scenario.addAllDay("Hiking", on: monday.advanced(by: 3)...monday.advanced(by: 4))
        let lefts = drawing.marks.compactMap(\.dot?.left)
        #expect(lefts.count == 2 && abs((lefts.last ?? 0) - (440 - 20 - 86 - 28 - 8)) < 0.001)
        #expect((lefts.first ?? 0) > 20 + 38 * hour)
    }

    @Test
    mutating func `a longer week has its place before the strip has come to its height`() {
        for day in 0..<5 {
            scenario.add("Focus", on: monday.advanced(by: day), at(8)..<at(20))
        }
        // The strip comes from 40 hours, and this week has 60.
        #expect(drawing.blocks.allSatisfy { $0.right < 440 - 20 - 86 - 28 })
        let settled = scenario.weekPicture()
            .drawing(
                Pose.resting(on: scenario.today).with(.hours, 60),
                in: .usual,
                nil,
                width: Ruler.width(of:_:),
            )
        #expect(settled.blocks == drawing.blocks)
    }

    @Test
    mutating func `today is underlined, and only in the present week`() {
        scenario.addOrdinaryDays(monday...monday.advanced(by: 11))
        let line = drawing.marks.first { $0.tone == .now }
        let wednesday = 20 + 20 * hour
        #expect(line?.line.map { ($0.left - wednesday).rounded() } == [-5, 5])
        #expect(abs((line?.line.first?.top ?? 0) - level - 17) < 0.67)
        let next = scenario.weekPicture(monday, monday.advanced(by: 7))
            .drawing(
                .resting(on: monday.advanced(by: 7)),
                in: .usual,
                nil,
                width: Ruler.width(of:_:),
            )
        #expect(!next.blocks.isEmpty && !next.marks.contains { $0.tone == .now })
    }

    @Test
    mutating func `a week with the days on site open is a small line with its target`() {
        scenario.addOrdinaryDays(monday...monday.advanced(by: 4))
        scenario.addAllDay("Hiking", on: monday...monday)
        let small = scenario.weekPicture()
            .drawing(.resting(.attendance(.week)), in: .usual, scenario.week().note) { text, _ in
                Double(text.count)
            }
        #expect(small.blocks.count == 5 && small.blocks.allSatisfy { $0.height == 9 })
        #expect(small.labels.isEmpty && small.note == nil)
        #expect(small.marks.count { $0.tone == .ink && !$0.line.isEmpty } == 2)
        #expect(!small.marks.contains { $0.tone == .now })
    }

    @Test
    mutating func `the settings and a week that has not been read show nothing`() {
        scenario.addOrdinaryDays(monday...monday.advanced(by: 4))
        let picture = scenario.weekPicture()
        for pose in [Pose.resting(.settings(nil)), .resting(on: monday.advanced(by: 70))] {
            let nothing = picture.drawing(pose, in: .usual, nil, width: Ruler.width(of:_:))
            #expect(nothing == WeekDrawing(marks: [], rows: [], note: nil))
        }
        // With text this large the screen is a list.
        let large = Room(size: Size(width: 440, height: 700), text: 2)
        #expect(scenario.drawing(in: large).marks.isEmpty && !large.fits)
    }
}
