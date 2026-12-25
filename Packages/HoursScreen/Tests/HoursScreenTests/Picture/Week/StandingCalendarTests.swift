import HoursCore
import Testing

@testable import HoursScreen

/// The events of another calendar in the days of the week, where these always stand.
struct StandingCalendarTests {
    private static let monday = Day(12, 10, 2_026)
    private static let training = CalendarID("Training")
    private static let club = CalendarID("Club")

    private var scenario = Scenario()

    init() {
        let days = Array(Self.monday...Self.monday.advanced(by: 5))
        scenario.addOrdinaryDays(days[0]...days[3])
        scenario.addAllDay("Hiking", on: days[4]...days[4])
        scenario.calendars += ["Training", "Club"]
        scenario.add("Run", on: days[0], at(18)..<at(19, 30), in: "Training")
        scenario.add("Swimming", on: days[0], at(10)..<at(12), in: "Training")
        scenario.add("Yoga", on: days[2], at(18)..<at(20), in: "Training")
        scenario.add("Meeting", on: days[5], at(5)..<at(9), in: "Club")
    }

    private func drawing(_ pose: Pose, _ room: Room = .window(1_120)) -> WeekDrawing {
        scenario.drawing(pose, in: room)
    }

    /// Returns the pose in which a calendar rests in the days of a week.
    private func open(_ calendar: CalendarID, in arrangement: Arrangement = .sheet) -> Pose {
        .resting(.other(calendar, .week), in: arrangement)
    }

    /// Returns a pose between two calendars, the first one of which may be the work.
    private func between(_ last: CalendarID?, _ next: CalendarID, _ part: Double) -> Pose {
        var pose = open(next)
        if let last {
            pose.calendars = CalendarMix(named: next, parts: [last: 1 - part, next: part])
        } else {
            pose.calendar = part
        }
        return pose
    }

    @Test(arguments: [Arrangement.page, .sheet])
    func `the days show the events of a calendar, full and quieter than those of the work`(
        arrangement: Arrangement
    ) {
        let room = Room.window(arrangement == .page ? 860 : 1_120)
        let shown = drawing(open(Self.training, in: arrangement), room)
        let blocks = shown.marks.filter { $0.block != nil && $0.tone != .open }
        #expect(blocks.count == 3 && blocks.allSatisfy { $0.tone == .soft && !$0.isOutlined })
        let names = shown.labels.filter { ["Swimming", "Yoga"].contains($0.text) }
        #expect(names.map(\.mark.tone) == [.siteText, .siteText])
        // Neither a way to work nor a day off belongs to it.
        #expect(!shown.marks.contains { $0.tone == .site || $0.dot != nil })
        #expect(!shown.labels.map(\.text).contains("Hiking"))
    }

    @Test
    func `only its hours stand at the right of the days`() {
        let rows = drawing(open(Self.training)).rows
        #expect(rows.map(\.hours.tone) == [.ink, .soft, .ink, .soft, .soft])
        #expect(rows.allSatisfy { $0.hours.opacity == 1 })
    }

    @Test
    func `its name stands at the left on the foot of the times, cut where it is too long`() throws {
        let shown = drawing(open(Self.training))
        let name = try #require(shown.labels.first { $0.text == "Training" }?.mark)
        let time = try #require(shown.labels.first { $0.text == "08:00" }?.mark.label)
        #expect(name.tone == .ink && name.label?.style.weight == .semibold)
        #expect(name.label?.foot == time.foot)
        #expect(name.label?.room.left == shown.rows.first?.weekday.spot.left)
        #expect(!drawing(.resting(in: .sheet)).labels.map(\.text).contains("Training"))
        var other = scenario
        other.calendars.append("Neighbourhood")
        let calendar = CalendarID("Neighbourhood")
        let long = other.drawing(open(calendar), in: .window(1_120)).labels.map(\.text)
        // Ten letters are 78 wide.
        #expect(long.contains("Neighbour…"))
    }

    @Test
    func `a day at the weekend has a row for it, and an early event widens the times`() {
        let shown = drawing(open(Self.club))
        #expect(shown.rows.map(\.id.weekday).last == .saturday && shown.rows.count == 6)
        #expect(shown.labels.map(\.text).contains("08:00"))
        let early = shown.marks.filter { $0.tone == .soft && $0.block != nil }
        #expect(early.count == 1)
    }

    @Test(arguments: [nil, CalendarID("Club")])
    func `the old events have gone before the new ones come`(last: CalendarID?) {
        let old = drawing(between(last, Self.training, 0.3))
        let next = drawing(between(last, Self.training, 0.7))
        let middle = drawing(between(last, Self.training, 0.5))
        let name = last == nil ? "Project" : "Meeting"
        #expect(old.labels.map(\.text).contains(name))
        #expect(!old.labels.map(\.text).contains("Yoga"))
        #expect(next.labels.map(\.text).contains("Yoga"))
        #expect(!next.labels.map(\.text).contains(name))
        #expect(middle.blocks.isEmpty && middle.rows.count >= 5)
        #expect(middle.rows.prefix(5).allSatisfy { $0.weekday.opacity == 1 })
        #expect(middle.rows.allSatisfy { $0.hours.opacity == 0 })
    }

    @Test(arguments: [nil, CalendarID("Club")])
    func `nothing jumps from one calendar to the next one`(last: CalendarID?) {
        let draw = scenario.drawings(in: .fine(1_120))
        #expect(Seen.jump(from: 0, to: 1) { draw(between(last, Self.training, $0)) } == nil)
    }

    @Test
    mutating func `nothing jumps where the names of the days still wait for the work`() {
        scenario.add("Night", on: Self.monday, at(0)..<at(8))
        let draw = scenario.drawings(in: .fine(760))
        let pose = open(Self.training, in: .page)
        #expect(Seen.jump(from: 0.8, to: 1) { draw(pose.with(.page, $0)) } == nil)
    }

    @Test
    mutating func `without a calendar for the work the days stand with their times`() {
        scenario.removeCalendar(Scenario.work)
        let shown = drawing(.resting(in: .sheet))
        #expect(shown.rows.count == 5 && shown.blocks.isEmpty)
        #expect(shown.rows.allSatisfy { $0.hours.tone == .soft && $0.hours.opacity == 1 })
        #expect(shown.labels.map(\.text) == ["08:00", "12:00", "16:00", "20:00"])
        #expect(!shown.marks.contains { $0.dot != nil })
        #expect(drawing(open(Self.training)).rows.map(\.hours.tone).first == .ink)
        // In the column no line of the week can be drawn.
        #expect(drawing(.resting(), .usual).marks.isEmpty)
    }

    @Test(arguments: [nil, Place.Open.other(training, .week)])
    func `before the first reading no day stands`(open: Place.Open?) {
        let picture = WeekPicture(above: StripPicture(scenario.unread, .british))
        let pose = Pose.resting(open, in: .sheet)
        let drawing = picture.drawing(pose, in: .window(1_120), nil, width: Ruler.width(of:_:))
        #expect(drawing.rows.isEmpty && drawing.marks.isEmpty)
    }

    @Test
    func `on the way to the column the work has come back before its days get into their line`() {
        let room = Room.window(1_120)
        let line = { (page: Double) in
            let pose = open(Self.training, in: .page).with(.page, page)
            return drawing(pose, room).marks.filter { $0.tone == .soft && $0.block != nil }
        }
        #expect(line(1).count == 3 && line(0.8).isEmpty && line(0).isEmpty)
        let closed = open(Self.training, in: .page).with(.page, 0)
        #expect(drawing(closed, room) == drawing(closed.with(.calendar, 0), room))
    }
}
