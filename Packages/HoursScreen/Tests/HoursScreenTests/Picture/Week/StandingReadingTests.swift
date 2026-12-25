import HoursCore
import Testing

@testable import HoursScreen

/// The event that is read in a window in which the days always stand.
struct StandingReadingTests {
    private static let tuesday = Day(13, 10, 2_026)

    private var scenario = Scenario()

    init() {
        scenario.select("Train", in: .commute)
        scenario.calendars.append("Training")
    }

    /// Returns the week in a window while an event of a day is read.
    private func reading(
        _ position: Int = 0,
        of day: Day = tuesday,
        seen: Double = 1,
        in pose: Pose = .resting(in: .sheet),
        on room: Room = .window(1_120),
    ) -> WeekDrawing {
        let event = EventReading(DayEvent(day: day, position: position), seen: seen)
        return scenario.drawings(in: room, reading: event)(pose)
    }

    /// Returns the texts that stand in ink on the line of the times.
    private func line(_ drawing: WeekDrawing) -> [Label] {
        drawing.marks.filter { $0.tone == .ink }
            .compactMap(\.label)
            .filter { $0.foot < drawing.rows[0].box.top }
    }

    @Test
    mutating func `its times stand over the line, with two lines down to its block`() throws {
        scenario.add("Focus", on: Self.tuesday, at(9)..<at(12))
        let drawing = reading()
        let block = try #require(drawing.blocks.first)
        let ends = line(drawing)
        // The block says the name already.
        #expect(ends.map(\.texts) == [["09:00"], ["12:00"]])
        #expect(ends.allSatisfy { $0.style.weight == .semibold })
        let feet = drawing.labels.filter { $0.text == "20:00" }.compactMap(\.mark.label?.foot)
        #expect(ends.map(\.foot) == feet + feet)
        let lines = drawing.marks.filter { $0.tone == .soft && $0.line.count == 2 }
        #expect(lines.count == 2)
        for (mark, edge) in zip(lines, [block.left, block.right]) {
            #expect(abs(mark.line[0].left - edge) < 0.51)
            #expect(abs(mark.line[0].top - feet[0] - 5) < 0.51)
            #expect(abs(mark.line[1].top - block.top) < 0.51)
        }
        // The times of the scale beside it make room.
        let hours = drawing.marks.compactMap(\.label?.texts.first)
        #expect(!hours.contains("08:00") && hours.contains("16:00"))
    }

    @Test
    mutating func `an hour of the scale goes as soon as a time comes closer than 8`() throws {
        var hidden: Set<Bool> = []
        for minute in stride(from: 0, to: 60, by: 4) {
            scenario.events.removeAll()
            scenario.add("Focus", on: Self.tuesday, at(9, minute)..<at(14))
            let noon = { (drawing: WeekDrawing) in
                drawing.labels.first { $0.text == "08:00" }?.mark.label?.drawn
            }
            let hour = try #require(
                noon(scenario.drawing(.resting(in: .sheet), in: .window(1_120)))
            )
            let read = reading()
            let start = try #require(line(read).first?.drawn)
            #expect((noon(read) == nil) == (start.left - hour.right < 8), "\(minute)")
            hidden.insert(noon(read) == nil)
        }
        #expect(hidden == [true, false])
    }

    @Test(arguments: [(11, false), (20, true)])
    mutating func `the times of a short event move apart, and its name stands beside them`(
        hour: Int,
        isBefore: Bool,
    ) throws {
        scenario.add("Focus", on: Self.tuesday, at(hour)..<at(hour, 15))
        scenario.add("Review", on: Self.tuesday, at(hour, 15)..<at(hour, 30))
        let texts = line(reading(1))
        #expect(texts.map(\.texts) == [["\(hour):15"], ["\(hour):30"], ["Review"]])
        let spans = texts.map { label in
            let left = label.room.left
            return left...(left + Ruler.width(of: label.texts[0], label.style))
        }
        #expect(abs(spans[1].lowerBound - spans[0].upperBound - 12) < 0.51)
        let gap =
            isBefore
            ? spans[0].lowerBound - spans[2].upperBound
            : spans[2].lowerBound - spans[1].upperBound
        #expect(abs(gap - 12) < 0.51)
        let right = try #require(reading(1).rows.first?.hours.spot.left)
        #expect(spans.allSatisfy { $0.upperBound < right + 0.51 })
    }

    @Test
    mutating func `a way to work says so, and its lines end before its own`() throws {
        scenario.add("Train", on: Self.tuesday, at(7, 15)..<at(8))
        scenario.add("Focus", on: Self.tuesday, at(9)..<at(12))
        let drawing = reading(0)
        #expect(line(drawing).last?.texts == ["Train, commute"])
        let way = try #require(drawing.marks.first { $0.tone == .site && $0.line.count == 2 })
        let lines = drawing.marks.filter { $0.tone == .soft && $0.line.count == 2 }
        #expect(lines.allSatisfy { abs(way.line[0].top - $0.line[1].top - 1) < 0.51 })
    }

    @Test
    mutating func `a day off whose row has no room for the reason says it there`() {
        scenario.addAllDay("Hiking", on: Self.tuesday...Self.tuesday)
        scenario.add("Focus", on: Self.tuesday, at(7)..<at(21))
        #expect(!reading(seen: 0).labels.map(\.text).contains("Hiking"))
        // Neither beside its times nor in the row is any room, but between them.
        let texts = line(reading())
        #expect(texts.map(\.texts) == [["07:00"], ["21:00"], ["Hiking, Focus"]])
        #expect(
            texts[2].room.left > texts[0].room.right && texts[2].room.right < texts[1].room.left
        )
        scenario.events.removeLast()
        scenario.add("Focus", on: Self.tuesday, at(9)..<at(12))
        #expect(line(reading()).map(\.texts) == [["09:00"], ["12:00"]])
    }

    @Test
    mutating func `a name that has no room on either side is cut on the larger one`() throws {
        let title = String(repeating: "Preparation of the yearly report ", count: 4)
        scenario.add(title, on: Self.tuesday, at(13)..<at(13, 10))
        let name = try #require(line(reading(on: .window(760))).last)
        #expect(name.texts[0].hasSuffix("…") && name.texts[0].hasPrefix("Preparation of the"))
        let row = try #require(reading(on: .window(760)).rows.first)
        #expect(name.room.left >= row.weekday.spot.left)
    }

    @Test
    mutating func `it is an event of the calendar whose events stand in the days`() {
        scenario.add("Focus", on: Self.tuesday, at(9)..<at(12))
        scenario.add("Run", on: Self.tuesday, at(9)..<at(9, 15), in: "Training")
        let pose = Pose.resting(.other(CalendarID("Training"), .week), in: .sheet)
        #expect(line(reading(in: pose)).map(\.texts).contains(["09:15"]))
        // Its name makes room where a text comes near.
        scenario.events.removeLast()
        scenario.add("Run", on: Self.tuesday, at(7)..<at(7, 15), in: "Training")
        #expect(!line(reading(in: pose)).map(\.texts).contains(["Training"]))
        #expect(line(reading(of: Day(14, 10, 2_026), in: pose)).map(\.texts) == [["Training"]])
    }

    @Test
    mutating func `nothing is read in the column or of an event that is not there`() {
        scenario.add("Focus", on: Self.tuesday, at(9)..<at(12))
        let sheet = scenario.window(.window(1_120))
        #expect(reading(1) == sheet && reading(seen: 0) == sheet)
        #expect(reading(of: Day(20, 10, 2_026)) == sheet)
        let column = Pose.resting(.hours(.week))
        #expect(
            reading(in: column, on: .window(440)) == scenario.drawing(column, in: .window(440))
        )
    }

    @Test(arguments: [Pose.Part.sheet, .week, .calendar, nil])
    mutating func `it comes and goes evenly`(part: Pose.Part?) {
        scenario.add("Focus", on: Self.tuesday, at(9)..<at(9, 40))
        scenario.add("Late", on: Day(20, 10, 2_026), at(5)..<at(9, 40))
        scenario.add("Run", on: Self.tuesday, at(9)..<at(12), in: "Training")
        let pose = Pose.resting(.other(CalendarID("Training"), .week), in: .sheet)
        let event = DayEvent(day: Self.tuesday, position: 0)
        let whole = scenario.drawings(in: .fine(1_120), reading: EventReading(event, seen: 1))
        let jump = Seen.jump(from: 0, to: 1) { way in
            guard let part else { return reading(seen: way, on: .fine(1_120)) }
            return whole(pose.with(part, part == .week ? pose.week + way : way))
        }
        #expect(jump == nil)
    }
}
