import HoursCore
import Testing

@testable import HoursScreen

/// How much is seen of a mark after a part of a way, by the numbers of the design.
struct WayInNumbersTests {
    private var scenario = Scenario()
    private let monday = Day(12, 10, 2_026)
    private var friday: Day { monday.advanced(by: 4) }

    init() throws {
        try scenario.setTarget(40)
        scenario.addOrdinaryDays(monday...monday.advanced(by: 3))
        scenario.add("Focus", on: friday, at(8)..<at(16))
    }

    private func same(_ one: Double?, _ other: Double) -> Bool {
        one.map { abs($0 - other) < 0.001 } == true
    }

    private func drawing(_ part: Pose.Part, _ value: Double) -> WeekDrawing {
        scenario.weekPicture()
            .drawing(
                Pose.resting(on: scenario.today).with(part, value),
                in: .usual,
                nil,
                width: Ruler.width(of:_:),
            )
    }

    /// Returns the picture on the way to the next week.
    private func week(_ part: Double, opening: Double = 0) -> WeekDrawing {
        let start = Pose.resting(on: scenario.today).with(.opening, opening)
        return scenario.weekPicture(monday, monday.advanced(by: 7))
            .drawing(
                start.with(.week, start.week + part),
                in: .usual,
                nil,
                width: Ruler.width(of:_:),
            )
    }

    private func notch(_ drawing: WeekDrawing) -> Double? {
        drawing.marks.first { $0.tone == .ink && !$0.line.isEmpty }?.opacity
    }
    private func today(_ drawing: WeekDrawing) -> Double? {
        drawing.marks.first { $0.tone == .now }?.line.map(\.left).reduce(0) { $1 - $0 }
    }

    @Test
    func `the line goes with the first part of a way to something else`() {
        #expect(same(notch(drawing(.opening, 0.08)), 0.5))
        #expect(notch(drawing(.share, 0.15)) == 1)
        #expect(same(drawing(.share, 0.15).labels.first?.mark.opacity, 0.5))
        let halves = [
            drawing(.opening, 0.08), drawing(.share, 0.15), drawing(.settings, 0.07), week(0.225),
        ]
        #expect(halves.map(today).allSatisfy { abs(($0 ?? 0) - 5) < 0.34 })
        #expect(same(drawing(.settings, 0.07).marks.first { $0.tone == .home }?.opacity, 0.5))
    }

    @Test
    func `the scale comes at the end of the way, and its times last`() {
        #expect(same(drawing(.opening, 0.8).marks.first { $0.tone == .edge }?.opacity, 0.5))
        let time = drawing(.opening, 0.91).labels.first { $0.text == "12:00" }
        #expect(same(time?.mark.opacity, 0.775 * 0.5))
        let block = Room.usual.opening(.rows(5), onSite: 1).block
        #expect(abs((drawing(.opening, 0.25).blocks.last?.height ?? 0) - (22 + block) / 2) < 0.34)
    }

    @Test
    func `the texts of a day follow it into its row`() {
        let opening = Room.usual.opening(.rows(5), onSite: 1)
        for step in 0...100 {
            let part = Double(step) / 100
            let drawing = drawing(.opening, part)
            let sides = (0..<5).map { opening.position(of: $0, after: part).sideways }
            let seen = { (text: String) in
                drawing.labels.first { $0.text == text }?.mark.opacity ?? 0
            }
            // Friday has one event and Wednesday a way to work.
            #expect(same(seen("Focus"), ((sides[4] - 0.5) / 0.3).clamped(to: 0...1)))
            #expect(same(seen("F"), (1 - sides[4] / 0.25).clamped(to: 0...1)))
            let ways = drawing.marks.filter { $0.tone == .site && !$0.line.isEmpty }
            #expect(
                same(ways.map(\.opacity).max() ?? 0, ((sides[3] - 0.7) / 0.3).clamped(to: 0...1))
            )
        }
    }

    @Test
    mutating func `from week to week everything has its part of the way`() {
        scenario.events = []
        scenario.add("Focus", on: monday, at(8)..<at(12))
        scenario.add("Focus", on: monday.advanced(by: 7), at(8)..<at(16))
        scenario.addCommute(on: monday.advanced(by: 7))
        scenario.add("Review", on: monday.advanced(by: 8), at(8)..<at(16))
        let hour = (440 - 20 - 86 - 28 - 20) / 42.4
        // It sets out gently: after a quarter of the way it is at 0.15625.
        #expect(abs((week(0.25).blocks.first?.width ?? 0) - 4.625 * hour + 2.5) < 0.34)
        #expect(
            same(week(0.25).marks.last { $0.tone == .home && $0.outline != nil }?.opacity, 0.3125)
        )
        // The day at home becomes one on site, and in between its letter has no ground.
        let letters = [0.2, 0.5, 0.8].map { week($0).labels.first { $0.text == "M" }?.mark }
        #expect(letters.map { $0?.tone } == [.ink, nil, .siteText])
        #expect(same(letters[0]?.opacity, (1 - 0.208 - 0.6) / 0.35))
        #expect(
            same(
                week(0.8, opening: 1).labels.first { $0.text == "Review" }?.mark.opacity,
                0.25 / 0.45,
            )
        )
        #expect(same(week(0.8, opening: 1).marks.last { $0.tone == .home }?.opacity, 0.25 / 0.45))
    }

    @Test
    mutating func `an hour comes in at the end of the scale`() {
        scenario.add("Early", on: monday.advanced(by: 7), at(5, 30)..<at(8))
        // The scale has gone from 7:00 to 5.704, and there an hour is 20.608 wide.
        let first = week(0.6, opening: 1).marks.first { $0.tone == .edge }
        #expect(abs((first?.line.first?.left ?? 0) - 88 - 0.296 * 20.608) < 0.34)
        #expect(abs((first?.opacity ?? 0) - (0.296 * 20.608 - 1) / 7) < 0.001)
    }
}
