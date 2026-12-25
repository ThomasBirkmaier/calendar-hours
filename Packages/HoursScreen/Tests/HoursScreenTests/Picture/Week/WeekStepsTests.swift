import HoursCore
import Testing

@testable import HoursScreen

/// What the line of a week has room for while another reading changes its hours.
struct WeekStepsTests {
    private static let monday = Day(12, 10, 2_026)
    private static let friday = monday.advanced(by: 4)

    /// Creates work of 7.5 hours from Monday to Wednesday and of some hours on Friday.
    private func scenario(_ hours: Int) throws -> Scenario {
        var scenario = Scenario()
        try scenario.setTarget(36)
        for day in 0..<3 {
            scenario.add("Focus", on: Self.monday.advanced(by: day), at(8)..<at(15, 30))
        }
        if hours > 0 { scenario.add("Focus", on: Self.friday, at(8)..<at(8 + hours)) }
        return scenario
    }

    /// Returns the week after a part of the way from one reading to the next one.
    private func way(from last: Scenario, to next: Scenario) -> (Double) -> WeekDrawing {
        let drawing = drawing(from: last, to: next)
        return { drawing($0, 0) }
    }

    /// Returns the same with a part of the week open.
    private func drawing(
        from last: Scenario,
        to next: Scenario,
    ) -> (_ part: Double, _ opening: Double) -> WeekDrawing {
        let (before, after) = (last.picture, next.picture)
        let pose = Pose.resting(on: last.today).with(.hours, before.mostHours)
        let picture = WeekPicture(above: after.replacing(before, on: StripScale(pose)))
        return { part, opening in
            let hours = before.mostHours.mixed(with: after.mostHours, part)
            return picture.drawing(
                pose.with(.renewal, part).with(.hours, hours).with(.opening, opening),
                in: Room(size: Size(width: 440, height: 700), density: 60),
                next.week().note,
                width: Ruler.width(of:_:),
            )
        }
    }

    @Test(arguments: [(3, 2), (2, 3), (3, 0), (0, 3), (1, 0), (0, 1)])
    func `a day comes and goes evenly, and so does its letter`(last: Int, next: Int) throws {
        let way = way(from: try scenario(last), to: try scenario(next))
        #expect(Seen.jump(from: 0, to: 1, way) == nil)
        #expect([0.0, 1].map { way($0).blocks.count } == [last, next].map { $0 > 0 ? 4 : 3 })
    }

    @Test
    func `a day whose last event has gone leaves the line as the week opens`() throws {
        let drawing = drawing(from: try scenario(3), to: try scenario(0))
        #expect(drawing(0.3, 0).blocks.count == 4 && drawing(0.3, 1).blocks.count == 3)
        #expect(Seen.jump(from: 0, to: 1) { drawing(0.3, $0) } == nil)
    }

    @Test
    func `a letter that has room in one of two readings goes with its room`() throws {
        let seen = { (last: Int, next: Int, parts: [Double]) in
            let way = way(from: try scenario(last), to: try scenario(next))
            return parts.map { part in
                way(part).labels.first { $0.text == Weekday.friday.letter }?.mark.opacity ?? 0
            }
        }
        let (goes, comes) = (
            try seen(3, 2, [0, 0.5, 0.9, 1]), try seen(2, 3, [1, 0.5, 0.1, 0]),
        )
        #expect(goes == comes && goes[0] == 1 && goes[3] == 0)
        #expect(goes[1] > goes[2] && goes[2] > 0)
    }

    @Test(arguments: [(10, 13), (13, 10), (11, 13)])
    func `the thin line up to the target comes and goes evenly`(last: Int, next: Int) throws {
        // The target is 36, and the other days have 22.5 hours together.
        let way = way(from: try scenario(last), to: try scenario(next))
        #expect(Seen.jump(from: 0, to: 1, way) == nil)
    }

    @Test
    func `the marks of a target that goes to none or comes from none do so evenly`() throws {
        let usual = try scenario(8)
        var off = usual
        off.addAllDay("Hiking", on: Self.monday...Self.friday)
        for (last, next, ends) in [(usual, off, [1.0, 0]), (off, usual, [0, 1])] {
            let way = way(from: last, to: next)
            let seen = stride(from: 0.0, through: 1, by: 0.01)
                .map { part in
                    way(part).marks.first { $0.tone == .ink && !$0.line.isEmpty }?.opacity ?? 0
                }
            #expect([seen.first, seen.last] == ends)
            #expect(zip(seen, seen.dropFirst()).allSatisfy { abs($0 - $1) < 0.21 })
        }
    }

    @Test
    func `another week that becomes the longest one moves the days and dots evenly`() throws {
        var last = try scenario(3)
        last.addAllDay("Hiking", on: Self.friday.advanced(by: -1)...Self.friday.advanced(by: -1))
        var next = last
        for day in -7..<(-3) {
            next.add("Focus", on: Self.monday.advanced(by: day), at(4)..<at(23))
        }
        let way = way(from: last, to: next)
        #expect(way(0) == self.way(from: last, to: last)(1))
        #expect(way(0).labels.count == way(1).labels.count + 1)
        #expect(Seen.jump(from: 0, to: 1, way) == nil)
    }
}
