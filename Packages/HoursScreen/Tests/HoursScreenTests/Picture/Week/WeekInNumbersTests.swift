import HoursCore
import Testing

@testable import HoursScreen

/// The numbers of the design, each at one mark of an ordinary week on a usual phone.
struct WeekInNumbersTests {
    private var scenario = Scenario()
    private let monday = Day(12, 10, 2_026)
    private var friday: Day { monday.advanced(by: 4) }

    private var line: WeekDrawing { scenario.drawing() }
    private var open: WeekDrawing { scenario.drawing(opening: 1) }

    init() throws {
        try scenario.setTarget(40)
        scenario.addOrdinaryDays(monday...monday.advanced(by: 3))
    }

    /// Returns whether two numbers are the same but for what a computer rounds.
    private func same(_ one: Double?, _ other: Double) -> Bool {
        one.map { abs($0 - other) < 0.001 } == true
    }

    @Test
    func `a day in the line has its corners and its outline`() {
        let home = line.marks.first { $0.tone == .home }
        let site = line.marks.first { $0.tone == .site }
        #expect(home?.corners?.upper == 4 && home?.outline == 1)
        #expect(site?.corners?.upper == 4 && site?.corners?.lower == 4 && site?.outline == nil)
        let small = scenario.weekPicture()
            .drawing(.resting(.attendance(.week)), in: .usual, nil, width: Ruler.width(of:_:))
        let day = small.marks.first { $0.tone == .home }
        #expect(day?.corners?.upper == 2.5 && same(day?.outline, 2 / 3))
    }

    @Test
    mutating func `the target, the rest up to it and today have their widths`() throws {
        let notch = line.marks.first { $0.tone == .ink && !$0.line.isEmpty }
        let rest = line.marks.first { $0.tone == .rail }
        let today = line.marks.first { $0.tone == .now }
        #expect(same(notch?.weight, 4 / 3) && same(rest?.weight, 2 / 3))
        #expect(same(today?.weight, 5 / 3))
        // A target that is hardly there has no mark.
        for (minutes, count) in [(12, 0), (24, 2)] {
            try scenario.setTarget(0, minutes)
            #expect(line.marks.count { $0.tone == .ink && !$0.line.isEmpty } == count)
        }
    }

    @Test
    mutating func `an event has its corners and its outline, and less of both beside another one`()
    {
        let home = open.marks.first { $0.tone == .home }
        #expect(home?.corners?.upper == 5 && home?.outline == 1)
        scenario.events = []
        scenario.add("Focus", on: monday, at(8)..<at(10))
        // They are 3 minutes apart, which is 1.142 of a point.
        scenario.add("Review", on: monday, at(10, 3)..<at(12))
        let space = open.marks.first { $0.tone == .home }
        let points = space?.points ?? []
        let top = points.map(\.top).min() ?? 0
        let edge = points.filter { $0.top - top < 0.001 }.map(\.left)
        let box = space?.space ?? .zero
        #expect(same(edge.min().map { $0 - box.left }, 5))
        #expect(same(edge.max().map { box.right - $0 }, 1.142))
        let inside = open.marks.filter { $0.tone == .open && !$0.points.isEmpty }[1].space
        #expect(same(inside.map { $0.left - box.left }, 1))
        #expect(same(inside.map { box.right - $0.right }, 1.142 / 2))
    }

    @Test
    func `the hours of the day have a scale with fine lines`() {
        let ticks = open.marks.filter { $0.tone == .edge }
        #expect(ticks.count == 11 && ticks.allSatisfy { $0.opacity == 1 })
        #expect(ticks.allSatisfy { same($0.line[1].top - $0.line[0].top, 3) })
        #expect(ticks.allSatisfy { same($0.weight, 1 / 3) })
        let lines = open.marks.filter { $0.tone == .line }
        #expect(lines.allSatisfy { same($0.weight, 1 / 3) })
        #expect(
            lines.filter { $0.line[0].left == $0.line[1].left }.map(\.opacity) == [0.8, 0.8, 0.8]
        )
        let way = open.marks.first { $0.tone == .site && !$0.line.isEmpty }
        #expect(same(way?.weight, 5 / 3) && way?.opacity == 1)
    }

    @Test
    func `the texts have their styles and stand on their feet`() {
        let letter = line.labels.first { $0.text == "M" }?.mark.label
        #expect(letter?.style == TextStyle(size: 13, weight: .semibold))
        #expect(same(letter?.room.level, Room.usual.rest.line))
        let title = open.labels.first { $0.text == "Project" }?.mark
        #expect(title?.label?.style == TextStyle(size: 13, weight: .medium))
        #expect(title?.label?.room.height == 15.6 && title?.tone == .ink)
        let time = open.labels.first { $0.text == "12:00" }?.mark
        #expect(time?.label?.style == TextStyle(size: 13, weight: .regular) && time?.tone == .soft)
        #expect(same(time?.label?.room.level, Room.usual.open(onSite: 1).figure + 45 - 4.615))
        let note = open.labels.first { $0.text == "No work, no commute" }?.mark
        #expect(note?.label?.style == TextStyle(size: 15, weight: .regular) && note?.tone == .soft)
        // It has 3 beside it, and so has the ground below it.
        #expect(same(note?.label?.room.width, 19 * 9 + 6))
        let grounds = open.marks.filter { $0.tone == .open }.compactMap(\.block)
        #expect(
            grounds.contains { ground in
                note?.label.map { abs(ground.left - $0.room.left) < 0.5 } == true
                    && note?.label.map { abs(ground.width - $0.room.width) < 0.5 } == true
            }
        )
        #expect(open.rows.first?.hours.style == TextStyle(size: 17, weight: .semibold))
    }

    @Test
    func `without days on site the times of the day stand higher, as no line is above them`() {
        let times = scenario.weekPicture()
            .drawing(
                .resting(.hours(.week)).with(.onSite, 0),
                in: .usual,
                nil,
                width: Ruler.width(of:_:),
            )
        let time = times.labels.first { $0.text == "12:00" }?.mark.label
        #expect(same(time?.room.level, Room.usual.open(onSite: 0).figure + 29 - 4.615))
    }

    @Test
    mutating func `a title stands where 3 are free on both sides`() {
        for minutes in stride(from: 100, through: 140, by: 2) {
            scenario.events = []
            scenario.add("Focus", on: monday, at(8)..<(at(8) + minutes))
            let titles = open.labels.filter { $0.text == "Focus" }.map(\.mark.opacity)
            // Its letters are 39 wide, and an hour is 274 / 12.
            #expect(titles == (Double(minutes) / 60 * 274 / 12 >= 45 ? [1] : []))
        }
    }

    @Test
    mutating func `what lies behind comes first`() throws {
        scenario.addAllDay("Hiking", on: friday...friday)
        let marks = open.marks
        let block = try #require(
            marks.firstIndex { $0.tone == .home || $0.tone == .site && $0.line.isEmpty }
        )
        let scale = try #require(marks.lastIndex { $0.tone == .edge || $0.tone == .line })
        let name = try #require(marks.firstIndex { $0.label?.texts == ["Hiking"] })
        let title = try #require(marks.firstIndex { $0.label?.texts == ["Project"] })
        let way = try #require(marks.lastIndex { $0.tone == .site && !$0.line.isEmpty })
        #expect(marks[name - 1].tone == .open && scale < name - 1)
        #expect(name < block && way < block && block < title)
    }
}
