import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The line at the time that it is, in the row of today.
struct NowInRowTests {
    private static let week = Pose.resting(.hours(.week))
    private static let noon = at(12, 20)

    private var scenario = Scenario()
    private var today: Day { scenario.today }

    /// Returns the upright lines that stand for now.
    private static func lines(_ drawing: WeekDrawing) -> [Mark] {
        drawing.marks.filter { $0.tone == .now && $0.line.first?.left == $0.line.last?.left }
            .filter { !$0.line.isEmpty }
    }

    /// Returns what is seen at some minutes since the start of today, by default in the opened week
    /// of a phone, where the times go from 88 to 362.
    private func drawing(
        at minutes: Int = noon,
        _ pose: Pose = week,
        in room: Room = .usual,
    ) -> WeekDrawing { drawings(in: room)(minutes, pose) }

    private func drawings(in room: Room) -> (Int, Pose) -> WeekDrawing {
        let picture = WeekPicture(above: StripPicture(scenario.facts, .british))
        let start = scenario.clock.start(of: today)
        return { minutes, pose in
            let time = start + Double(minutes) * 60
            return picture.telling(time)
                .drawing(pose, in: room, nil, width: Ruler.width(of:_:))
        }
    }

    private func lines(at minutes: Int = noon, _ pose: Pose = week) -> [Mark] {
        Self.lines(drawing(at: minutes, pose))
    }

    /// Returns where a time lies on the usual scale of a phone.
    private func place(_ minutes: Int) -> Double {
        88 + (Double(minutes) / 60 - 7) * (362 - 88) / 12
    }

    /// Returns where something jumps while a number of a pose goes from 0 to 1.
    private func jump(
        _ part: Pose.Part,
        from pose: Pose = week,
        at minutes: Int = noon,
        in room: Room = .fine(440),
    ) -> Double? {
        let drawings = drawings(in: room)
        let start = part == .week ? pose.week : 0
        return Seen.jump(from: 0, to: 1) { drawings(minutes, pose.with(part, start + $0)) }
    }

    @Test(arguments: [Room.usual, .window(1_120)])
    mutating func `[SR-f782e2/AK-rf44] [SR-f782e2/AK-yj2j] it stands at the time in today's row`(
        room: Room
    ) throws {
        scenario.add("Focus", on: today, at(8)..<at(16))
        let isPhone = !room.arrangement.isWide
        let pose = Pose.resting(isPhone ? .hours(.week) : nil, in: room.arrangement)
        let drawing = drawing(at: Self.noon, pose, in: room)
        let row = try #require(drawing.rows.first { $0.id == today }).box
        let block = try #require(drawing.blocks.first)
        let place = block.left + block.width * (Double(Self.noon) / 60 - 8) / 8
        let spots = Self.lines(drawing).flatMap(\.line)
        #expect(spots.allSatisfy { abs($0.left - place) < 0.67 })
        #expect(abs((spots.map(\.top).min() ?? 0) - row.top) < 0.67)
        #expect(abs((spots.map(\.top).max() ?? 0) - row.bottom) < 0.67)
    }

    @Test
    mutating func `[SR-f782e2/AK-qccx] a minute later it stands a minute further on`() {
        scenario.add("Focus", on: today, at(8)..<at(10))
        for minutes in [Self.noon, Self.noon + 1] {
            let lines = lines(at: minutes)
            #expect(lines.count == 1)
            // It lies on whole pixels.
            #expect(abs((lines.first?.line[0].left ?? 0) - place(minutes)) < 0.17)
        }
    }

    @Test
    mutating func `[SR-f782e2/AK-sf42] no other week has one`() {
        scenario.add("Focus", on: today, at(8)..<at(16))
        scenario.add("Focus", on: today.advanced(by: 7), at(8)..<at(16))
        #expect(lines(at: Self.noon, .resting(.hours(.week), on: today.advanced(by: 7))).isEmpty)
    }

    @Test
    mutating func `[SR-f782e2/AK-y408] [SR-f782e2/AK-pbzf] it ends with the times of day`() {
        scenario.add("Focus", on: today, at(8)..<at(16))
        for (minutes, end) in [(at(7), 88.0), (at(19), 362)] {
            #expect(abs((lines(at: minutes).first?.line[0].left ?? 0) - end) < 0.17)
        }
        #expect(lines(at: at(19, 1)).isEmpty && lines(at: at(6, 59)).isEmpty)
    }

    @Test
    mutating func `[SR-f782e2/AK-w94f] a weekend without a row has none`() {
        scenario.add("Focus", on: today, at(8)..<at(16))
        scenario.today = Day(17, 10, 2_026)
        #expect(lines().isEmpty)
        scenario.add("Focus", on: today, at(8)..<at(10))
        #expect(lines().count == 1)
    }

    @Test
    mutating func `[SR-f782e2/AK-w5pd] a title that it meets stays whole`() throws {
        scenario.add("Workshop", on: today, at(9)..<at(16))
        let drawing = drawing()
        let level = try #require(drawing.rows.first { $0.id == today }).box.level
        let lines = drawing.marks.filter { [.now, .open].contains($0.tone) && !$0.line.isEmpty }
        #expect(lines.count == 4)
        let half = Design.Text.title.line / 2
        #expect(lines.flatMap(\.line).allSatisfy { abs($0.top - level) >= half - 0.01 })
        #expect(drawing.labels.first { $0.text == "Workshop" }?.mark.opacity == 1)
        // Beside the title it runs through the block.
        #expect(self.lines(at: at(9, 30)).count == 1)
    }

    @Test
    mutating func `the reason of a day off and a name beside its block stay whole too`() {
        scenario.add("Focus", on: today.advanced(by: 1), at(8)..<at(16))
        scenario.addAllDay("Hiking", on: today...today)
        #expect(lines(at: at(8)).count == 2 && lines().count == 1)
        scenario.events.removeLast()
        scenario.add("Workshop", on: today, at(12)..<at(12, 15))
        let sheet = Pose.resting(in: .sheet)
        let counts = [at(12, 30), at(16)]
            .map { Self.lines(drawing(at: $0, sheet, in: .window(1_120))).count }
        #expect(counts == [2, 1])
    }

    @Test
    mutating func `the line of the week and a week without times have none`() {
        #expect(lines().isEmpty)
        scenario.add("Focus", on: today, at(8)..<at(16))
        #expect(
            lines(at: Self.noon, .resting()).isEmpty
                && lines(at: Self.noon, Self.week.with(.opening, 0.5)).isEmpty
        )
    }

    @Test
    mutating func `it gets longer as the week opens and has its whole colour`() {
        scenario.add("Focus", on: today, at(8)..<at(10))
        let ways = stride(from: 0, through: 1, by: 0.01).map { Self.week.with(.opening, $0) }
        let lines = ways.compactMap { lines(at: Self.noon, $0).first }
        let lengths = lines.map { $0.line[1].top - $0.line[0].top }
        #expect(lines.allSatisfy { $0.opacity == 1 })
        #expect(lengths == lengths.sorted() && Set(lengths).count > 3)
    }

    @Test(arguments: [Pose.Part.opening, .week, .settings])
    mutating func `it comes and goes evenly on a phone`(part: Pose.Part) {
        scenario.add("Workshop", on: today, at(9)..<at(16))
        scenario.add("Focus", on: today.advanced(by: 7), at(10)..<at(18))
        #expect(jump(part) == nil)
    }

    @Test
    mutating func `it goes evenly with times that only one of two weeks has`() {
        scenario.add("Night", on: today, at(18)..<at(22))
        scenario.add("Focus", on: today.advanced(by: 7), at(8)..<at(16))
        #expect(jump(.week, at: at(20, 30)) == nil)
    }

    @Test(arguments: [(Pose.Part.page, 760.0), (.sheet, 1_120), (.calendar, 1_120)])
    mutating func `it goes evenly from one arrangement or calendar to another`(
        part: Pose.Part,
        width: Double,
    ) {
        scenario.add("Workshop", on: today, at(9)..<at(16))
        scenario.add("Run", on: today, at(17)..<at(21), in: "Training")
        let pose =
            part == .calendar
            ? Pose.resting(.other(CalendarID("Training"), .week), in: .sheet)
            : .resting(in: part == .page ? .column : .page)
        #expect(jump(part, from: pose, at: at(18), in: .fine(width)) == nil)
        #expect(jump(part, from: pose, in: .fine(width)) == nil)
    }

    @Test
    mutating func `nothing jumps while the time goes past a title`() {
        scenario.add("Workshop", on: today, at(9)..<at(16))
        let picture = WeekPicture(above: StripPicture(scenario.facts, .british))
        let start = scenario.clock.start(of: today) + 36_000
        let jump = Seen.jump(from: 0, to: 1) { way in
            picture.telling(start + way * 14_400)
                .drawing(Self.week, in: .fine(440), nil, width: Ruler.width(of:_:))
        }
        #expect(jump == nil)
    }
}
