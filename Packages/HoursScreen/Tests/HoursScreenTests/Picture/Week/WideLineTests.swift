import HoursCore
import Testing

@testable import HoursScreen

/// The line of the week for somebody who does not use days on site, which has the whole width.
struct WideLineTests {
    private var scenario = Scenario()
    private let monday = Day(12, 10, 2_026)
    private var friday: Day { monday.advanced(by: 4) }

    init() throws {
        try scenario.setTarget(36)
        scenario.select("Commute", in: .commute, isSelected: false)
        addWork(on: monday)
    }

    /// Adds 31.25 hours of work from Monday to Thursday.
    private mutating func addWork(on monday: Day) {
        scenario.addOrdinaryDays(monday...monday.advanced(by: 3))
        scenario.events.removeAll { $0.title == EventTitle("Commute") }
    }

    private func drawing(in room: Room = .usual) -> WeekDrawing {
        scenario.weekPicture()
            .drawing(
                Pose.resting(on: scenario.today).with(.onSite, 0),
                in: room,
                scenario.week().note,
                width: Ruler.width(of:_:),
            )
    }

    /// Returns where the target stands, which no pixel moves by more than a half.
    private func target(in room: Room = .usual) -> Double {
        drawing(in: room).marks.first { $0.tone == .ink && !$0.line.isEmpty }?.line[0].left ?? 0
    }

    /// Returns whether a widget has the target of the week above those of the month and the year.
    private func isInPlace(_ widget: WidgetPage) -> Bool {
        widget.rows[0].week?.target.map { abs($0 - Design.HoursLine.target) < 1e-9 } == true
    }

    @Test(arguments: [(375.0, 334.9), (402, 360.3), (440, 396)])
    func `[SR-07caefd9bcf7/AK-wqmj] the targets of week, month and year stand in one line`(
        width: Double,
        place: Double,
    ) {
        let room = Room(size: Size(width: width, height: 778))
        let columns = room.columns(Pose(onSite: 0))
        let below = columns.left.mixed(with: columns.hours, Design.HoursLine.target)
        #expect(abs(below - place) < 0.1 && abs(target(in: room) - below) < 0.2)
    }

    @Test
    mutating func `a day off moves the target by its hours, and its dot stands in their place`() {
        scenario.addAllDay("Hiking", on: friday...friday)
        let day = 400 * 0.94 / 5
        #expect(abs(target() - 396 + day) < 0.2)
        let dots = drawing().marks.compactMap(\.dot?.left)
        // This week has a bit more than its target of four days, so the dot stands behind them.
        let hours = (8.5 + 7.5 + 8 + 7.25) * day / 7.2
        #expect(dots.count == 1 && abs((dots.first ?? 0) - 20 - hours - day / 2) < 0.2)
        // Its reason is 54 wide and has room in the middle below it.
        let reason = drawing().note?.texts.first?.place.spot.left ?? 0
        #expect(abs(reason + 27 - (dots.first ?? 0)) < 0.2)
    }

    @Test
    mutating func `a longer week fills the line, and one without a target has the usual scale`()
        throws
    {
        scenario.add("Focus", on: friday, at(4)..<at(24))
        let hours = 8.5 + 7.5 + 8 + 7.25 + 20
        #expect(abs((drawing().blocks.last?.right ?? 0) - 420 + 1.25) < 0.34)
        #expect(abs(target() - 20 - 400 * 36 / hours) < 0.2)
        scenario.events.removeAll { $0.title == EventTitle("Focus") }
        let days = drawing().blocks
        scenario.removeCalendar(Scenario.vacation)
        #expect(drawing().blocks == days && target() == 0)
        try scenario.setTarget(0)
        let end = 20 + 400 * 31.25 / 42.4
        #expect(abs((drawing().blocks.last?.right ?? 0) - end + 1.25) < 0.34)
    }

    @Test(arguments: [
        (36, 13, 1), (36, 13, 2), (36, 13, 4), (30, 8, 1), (36, 9, 1), (0, 11, 2),
    ])
    mutating func `behind a long week each dot of a day off has a place of its own`(
        target: Int,
        hours: Int,
        off: Int,
    ) throws {
        try scenario.setTarget(target)
        scenario.events = []
        for day in 0..<5 {
            let date = monday.advanced(by: day)
            if day < 5 - off {
                scenario.add("Focus", on: date, at(6)..<at(6 + hours))
            } else {
                scenario.addAllDay("Hiking", on: date...date)
            }
        }
        let end = try #require(drawing().blocks.last?.right)
        let dots = drawing().marks.compactMap(\.dot?.left)
        #expect(dots.count == off && dots.last.map { $0 <= 420 - 8 + 0.01 } == true)
        // A dot is 7 wide.
        #expect(try #require(dots.first) - 3.5 > end + 1.5)
        #expect(zip(dots, dots.dropFirst()).allSatisfy { $1 - $0 > 7 + 2 })
    }

    @Test(arguments: [(18, 28.8), (0, 21.6)])
    mutating func `a target that begins in the middle of a week leaves its line in one place`(
        hours: Int,
        week: Double,
    ) throws {
        scenario.today = Day(30, 9, 2_026)
        scenario.events = []
        scenario.addWork(lasting: at(9), on: [scenario.today])
        try scenario.setTarget(hours, from: Month(10, of: 2_026))
        #expect(abs(target() - 396) < 0.2)
        // From Monday to Wednesday the last target counts, and then the next one.
        let end = 20 + 400 * 0.94 * 9 / week
        #expect(abs((drawing().blocks.last?.right ?? 0) - end + 1.25) < 0.34)
        #expect(try isInPlace(scenario.widget(.medium)))
    }

    @Test
    mutating func `before the month of the first target its line has the same scale`() throws {
        let days = drawing().blocks
        scenario.settings = Scenario().settings
        scenario.select("Commute", in: .commute, isSelected: false)
        #expect(target() == 0 && drawing().blocks != days)
        try scenario.setTarget(36, from: Month(1, of: 2_027))
        #expect(abs(target() - 396) < 0.2 && drawing().blocks == days)
        #expect(try isInPlace(scenario.widget(.medium)))
    }

    @Test(arguments: [(36, 42), (42, 36), (36, 0), (0, 36)])
    mutating func `another weekly target gives the line another scale evenly`(
        last: Int,
        next: Int,
    ) throws {
        try scenario.setTarget(last)
        let before = scenario.picture
        try scenario.setTarget(next)
        let pose = Pose.resting(on: scenario.today).with(.onSite, 0)
        let after = scenario.picture.replacing(before, on: StripScale(pose))
        let drawing = { (picture: StripPicture, part: Double) in
            WeekPicture(above: picture)
                .drawing(pose.with(.renewal, part), in: .usual, nil, width: Ruler.width(of:_:))
        }
        #expect(drawing(after, 0).blocks == drawing(before, 1).blocks)
        #expect(Seen.jump(from: 0, to: 1) { drawing(after, $0) } == nil)
    }

    @Test
    mutating func `on the way to a week with another target its scale changes evenly`() throws {
        let (last, next) = (Day(26, 10, 2_026), Day(2, 11, 2_026))
        try scenario.setTarget(18, from: Month(11, of: 2_026))
        for day in [last, next] { addWork(on: day) }
        let picture = scenario.weekPicture(last, next)
        let week = Pose.resting(on: last).with(.onSite, 0)
        let jump = Seen.jump(from: week.week, to: week.week + 1) { place in
            picture.drawing(week.with(.week, place), in: .usual, nil, width: Ruler.width(of:_:))
        }
        #expect(jump == nil)
    }
}
