import HoursCore
import Testing

@testable import HoursScreen

/// The line of the week while it fills at the start.
struct FillingLineTests {
    private static let monday = Day(12, 10, 2_026)
    private static let room = Room(size: Size(width: 440, height: 860), density: 60)

    private var scenario = Scenario()

    /// Creates four working days of 8 hours, two of them on site, and a day off.
    init() throws {
        try scenario.setTarget(36)
        for day in 0..<4 {
            scenario.add("Focus", on: Self.monday.advanced(by: day), at(8)..<at(16))
        }
        scenario.addAllDay("Hiking", on: Self.monday.advanced(by: 4)...Self.monday.advanced(by: 4))
    }

    /// Returns what tells how the week looks once a part of the line is there.
    ///
    /// The week is known only once for all parts, as in the app.
    private func drawings(opening: Double = 0) -> (Double) -> WeekDrawing {
        let picture = scenario.weekPicture()
        let note = scenario.week().note
        let pose = Pose.resting(on: scenario.today).with(.opening, opening)
        return { filling in
            picture.drawing(
                pose.with(.filling, filling),
                in: Self.room,
                note,
                width: Ruler.width(of:_:),
            )
        }
    }

    @Test
    func `the days fill one after the other from the left`() throws {
        let drawing = drawings()
        let whole = drawing(1).blocks.map(\.width)
        #expect(whole.count == 4 && drawing(0).blocks.isEmpty && drawing(0).labels.isEmpty)
        for (part, widths) in [(0.125, [0.5]), (0.5, [1, 1]), (0.875, [1, 1, 1, 0.5])] {
            let blocks = drawing(part).blocks.map(\.width)
            #expect(blocks.count == widths.count)
            #expect(zip(blocks, widths).allSatisfy { abs($0 - $1 * whole[0]) < 1.5 })
        }
        // The rest up to the target begins where the hours are there.
        let rest = drawing(0.5).marks.first { $0.tone == .rail }
        let last = try #require(drawing(0.5).blocks.last)
        #expect(abs((rest?.line.map(\.left).min() ?? 0) - last.right - 5.25) < 0.1)
        #expect(rest?.opacity == 1)
    }

    @Test
    func `everything else has its place from the first frame on`() {
        let drawing = drawings()
        let places = { (drawing: WeekDrawing) in
            drawing.marks.filter { $0.dot != nil || ($0.tone == .ink && !$0.line.isEmpty) }
        }
        #expect(places(drawing(0)).count == 3 && places(drawing(0)) == places(drawing(1)))
        #expect(drawing(0).note != nil && drawing(0).note == drawing(1).note)
    }

    @Test(arguments: [36, 20, 0], [0, 0.5])
    mutating func `nothing jumps while the line fills`(target: Int, opening: Double) throws {
        try scenario.setTarget(target)
        #expect(Seen.jump(from: 0, to: 1, drawings(opening: opening)) == nil)
    }
}
