import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The rows of the opened week on a usual phone, where the times go from 88 to 362.
struct OpenWeekTests {
    private var scenario = Scenario()
    private let monday = Day(12, 10, 2_026)
    private let hour = (362.0 - 88) / 12

    private var open: WeekDrawing { scenario.drawing(opening: 1) }
    /// The middles of the rows.
    private var levels: [Double] { open.rows.map(\.box.level) }

    /// Returns the blocks in the row of a day after Monday.
    private func blocks(of day: Int) -> [Box] {
        open.blocks.filter { abs($0.level - levels[day]) < 1 }
    }

    /// Returns where a time lies on the usual scale.
    private func place(_ time: Double) -> Double { 88 + (time - 7) * hour }

    @Test
    mutating func `each event stands in the row of its day at its time`() {
        scenario.addOrdinaryDays(monday...monday.advanced(by: 4))
        #expect(open.blocks.count == 10)
        let times = [(8.5, 12.5), (13, 17.5)]
        for (block, time) in zip(blocks(of: 0), times) {
            #expect(abs(block.left - place(time.0)) < 0.34)
            #expect(abs(block.right - place(time.1)) < 0.34)
            #expect(abs(block.height - Room.usual.opening(.rows(5)).block) < 0.34)
        }
        // The afternoon of Friday has no room for its name.
        #expect(open.labels.count { $0.text == "Project" } == 9)
        #expect(!open.labels.contains { $0.text == "M" })
    }

    @Test
    mutating func `events without a break are one block with a name for all`() {
        scenario.add("Focus", on: monday, at(8)..<at(12))
        scenario.add("Review", on: monday, at(11)..<at(13))
        scenario.add("Talk", on: monday, at(13)..<at(14))
        #expect(blocks(of: 0).count == 1)
        #expect(open.labels.contains { $0.text == "Focus +2" })
        scenario.add("Later", on: monday, at(14, 1)..<at(16))
        // A minute further on is another block that shares its wall.
        let (first, last) = (blocks(of: 0)[0], blocks(of: 0)[1])
        #expect(first.right <= last.left && last.left - first.right < 0.67)
    }

    @Test
    mutating func `the ways to work and back are lines at their times`() {
        scenario.addOrdinaryDays(monday.advanced(by: 1)...monday.advanced(by: 1))
        let way = open.marks.first { $0.tone == .site && !$0.line.isEmpty }?.line ?? []
        #expect(way.count == 2 && way.allSatisfy { abs($0.top - levels[1]) < 0.67 })
        #expect(abs(way[0].left - place(7.25)) < 0.34 && abs(way[1].left - place(8)) < 0.34)
        #expect(
            !scenario.drawing(opening: 0).marks.contains { $0.tone == .site && !$0.line.isEmpty }
        )
    }

    @Test
    mutating func `the hours of the day stand above the rows with a line through all of them`() {
        scenario.add("Focus", on: monday, at(8)..<at(12))
        let times = open.labels.filter { $0.text.contains(":") }
        #expect(times.map(\.text) == ["08:00", "12:00", "16:00"])
        #expect(times.map { ($0.mark.label?.room.middle ?? 0).rounded() } == [111, 202, 294])
        let lines = open.marks.filter { mark in
            let isUpright = mark.line.count == 2 && mark.line[0].left == mark.line[1].left
            return isUpright && ![.now, .open].contains(mark.tone)
        }
        // A short one at each of the 11 hours between both ends, and a long one at each time.
        #expect(lines.count == 14)
        let ends = open.rows.last.map { [$0.box.bottom] } ?? []
        #expect(lines.suffix(3).allSatisfy { abs($0.line[1].top - ends[0]) < 0.67 })
        #expect(open.marks.count { $0.tone == .line && $0.line[0].top == $0.line[1].top } == 4)
    }

    @Test(arguments: [(0.8, 4), (1, 6), (1.4, 6), (1.6, 12), (3.4, 0)])
    mutating func `the larger the text, the fewer hours are written`(text: Double, step: Int) {
        scenario.add("Focus", on: monday, at(0)..<at(24))
        let hours = scenario.times()
            .map { times in
                WeekRows(
                    times,
                    in: RowSpace(.column, in: .usual),
                    scenario.wallClock,
                    Ruler(text: text, width: Ruler.width(of:_:)),
                )
            }
        #expect(
            hours?.frame.times.map { Int($0.value.hour) }
                == (step == 0 ? [] : Array(stride(from: 0, to: 24, by: step)))
        )
    }

    @Test
    mutating func `[SR-2c058470ca47/AK-fx1f] the row of a day without an event says so`() {
        scenario.addOrdinaryDays(monday.advanced(by: 1)...monday.advanced(by: 4))
        let notes = open.labels.filter { $0.text == "No work, no commute" }
        #expect(notes.count == 1)
        #expect(abs((notes.first?.mark.label?.room.level ?? 0) - levels[0]) < 0.001)
        #expect(open.rows.first?.id == monday)
    }

    /// The narrowest screens, each with the largest text with which it is no list.
    @Test(
        arguments: [
            (Size(width: 320, height: 600), 1.0), (Size(width: 320, height: 1_000), 1.35),
            (Size(width: 320, height: 1_000), 1.46), (Size(width: 375, height: 667), 1.0),
            (Size(width: 440, height: 1_000), 1.5),
        ]
    )
    mutating func `[SR-2c058470ca47/AK-fx1f] it says so in every width and with large text`(
        screen: Size,
        text: Double,
    ) {
        scenario.addOrdinaryDays(monday.advanced(by: 1)...monday.advanced(by: 4))
        let room = Room(size: screen, text: text)
        #expect(room.fits)
        let note = scenario.drawing(opening: 1, in: room).labels
            .first { ["No work, no commute", "No events"].contains($0.text) }
        let width = Double(note?.text.count ?? 0) * 0.6 * 15 * text
        let right = (note?.mark.label?.room.middle ?? 0) + width / 2
        // The dash for no hours stands at the margin on the right.
        #expect(note?.mark.opacity == 1 && right < screen.width - 20 - 10 * text - 9)
    }

    @Test(arguments: [at(9)..<at(19), at(0)..<at(24)])
    mutating func `a day off full of work has its dot beside the date`(time: Range<Int>) {
        scenario.addAllDay("Hiking", on: monday...monday)
        scenario.add("Release", on: monday, time)
        let dot = open.marks.first { $0.dot != nil }
        #expect(dot?.dot?.left == 82 && dot?.opacity == 1)
        #expect(!open.labels.contains { $0.text == "Hiking" })
    }

    @Test
    mutating func `on its way into the row a name stays clear of its dot and of the hours`() {
        scenario.addOrdinaryDays(monday...monday.advanced(by: 3))
        for day in 0..<4 { scenario.add("Late", on: monday.advanced(by: day), at(18)..<at(20)) }
        scenario.addAllDay("Hiking", on: monday.advanced(by: 4)...monday.advanced(by: 4))
        let picture = scenario.weekPicture()
        for step in 0...100 {
            let pose = Pose.resting().with(.opening, Double(step) / 100)
            let drawing = picture.drawing(pose, in: .usual, nil, width: Ruler.width(of:_:))
            guard let name = drawing.labels.first(where: { $0.text == "Hiking" })?.mark,
                let room = name.label?.room, let dot = drawing.marks.compactMap(\.dot).first
            else { continue }
            #expect(room.right < 362 + 4 && dot.left + 3.5 <= room.left + 3.001)
        }
    }

    @Test
    mutating func `a Saturday with work has a row`() {
        #expect(open.rows.map(\.id) == (0..<5).map { monday.advanced(by: $0) })
        scenario.add("Project", on: monday.advanced(by: 5), at(10)..<at(11))
        #expect(open.rows.map(\.id) == (0..<6).map { monday.advanced(by: $0) })
        #expect(blocks(of: 5).count == 1)
    }

    @Test
    mutating func `a day off has its dot and its reason, also beside work`() {
        scenario.addAllDay("Hiking", on: monday...monday.advanced(by: 1))
        scenario.add("Focus", on: monday, at(8)..<at(12))
        let dots = open.marks.compactMap(\.dot)
        #expect(dots.map { $0.left.rounded() } == [(place(12) + 10).rounded(), 93])
        let names = open.labels.filter { $0.text == "Hiking" }
        #expect(names.count == 2)
        // No line of the hours goes through a name.
        let grounds = open.marks.filter { $0.tone == .open }.compactMap(\.block)
        for name in names.compactMap(\.mark.label?.room) {
            #expect(grounds.contains { $0.left <= name.left + 1 && $0.right >= name.right - 1 })
        }
    }

    @Test
    func `an empty week has its rows but no hours of the day`() {
        #expect(open.rows.count == 5 && open.labels.isEmpty)
        #expect(open.marks.count == 4 && open.marks.allSatisfy { $0.tone == .line })
    }

    @Test
    mutating func `a night, a minute and a whole day keep their places`() {
        scenario.add("Night", on: monday, at(22)..<at(30))
        scenario.add("Call", on: monday.advanced(by: 2), at(9)..<at(9, 1))
        scenario.add("Release", on: monday.advanced(by: 3), at(0)..<at(24))
        let ofNight = (362.0 - 88) / 24
        #expect(abs(blocks(of: 0)[0].right - 362) < 0.34)
        #expect(abs(blocks(of: 1)[0].left - 88) < 0.34)
        #expect(abs(blocks(of: 1)[0].width - 6 * ofNight) < 0.34)
        #expect(blocks(of: 2)[0].width >= 1.6 && blocks(of: 2)[0].width < 2.4)
        #expect(abs(blocks(of: 3)[0].width - 274) < 0.34)
    }

    @Test(arguments: [Day(29, 3, 2_026), Day(25, 10, 2_026)])
    mutating func `on a day on which the clocks change, the times are those of a clock`(day: Day) {
        scenario.clock = DayClock(timeZone: .init(identifier: "Europe/Berlin") ?? .gmt)
        scenario.today = day
        scenario.events = [
            .init(
                calendar: .init(Scenario.work),
                title: .init("Release"),
                time: .init(
                    from: scenario.clock.start(of: day),
                    to: scenario.clock.start(of: day.advanced(by: 1)),
                ),
            )
        ]
        #expect(open.blocks.count == 1 && abs((open.blocks.first?.width ?? 0) - 274) < 0.34)
    }
}
