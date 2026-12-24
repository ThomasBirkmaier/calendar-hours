import HoursCore
import Testing

@testable import HoursScreen

/// What is true of every week, everywhere on its way.
struct WeekWayTests {
    private let monday = Day(12, 10, 2_026)

    /// Returns a room of any size in which the picture has its place.
    private func room(_ dice: inout Dice) -> Room {
        let size = Size(
            width: Double.random(in: 375...1_400, using: &dice),
            height: Double.random(in: 640...1_000, using: &dice),
        )
        let large = Room(
            size: size,
            text: Double.random(in: 0.8...1.5, using: &dice),
            density: [2, 3].randomElement(using: &dice) ?? 3,
        )
        return large.fits ? large : Room(size: size)
    }

    @Test(arguments: 0..<5)
    func `nothing jumps while a week opens`(seed: Int) throws {
        var dice = Dice(seed)
        let (scenario, room) = (try Scenario.invented(seed), room(&dice))
        let picture = scenario.weekPicture()
        let facts = scenario.facts
        let jump = Coverage.jump(from: 0, to: 1) { part in
            let pose = Pose.resting().with(.opening, part)
            let state = OpenState(
                open: nil,
                shownDay: nil,
                showsNote: true,
                showsReasons: part < 0.16,
                showsDays: part > 0,
                showsRates: false,
            )
            let note = WeekPage.Note(Period(.week, containing: monday), state, facts, .british)
            return picture.drawing(pose, in: room, note, width: Ruler.width(of:_:))
        }
        #expect(jump == nil)
    }

    /// The days are just about to spread at the parts of the way that are neither 0 nor 1.
    @Test(arguments: [
        (0, 0), (1, 0), (2, 0), (14, 0.4), (22, 0.4), (23, 0.4), (5, 0.7), (0, 1), (1, 1),
    ])
    func `nothing jumps from one week to another, whether they are open or not`(
        seed: Int,
        opening: Double,
    ) throws {
        var dice = Dice(seed)
        let (scenario, room) = (try Scenario.invented(seed, weeks: 2), room(&dice))
        let picture = scenario.weekPicture(monday, monday.advanced(by: 7))
        let start = Pose.resting().with(.opening, opening)
        let state = scenario.state(nil)
        let facts = scenario.facts
        // Beside the second week lies one that has not been read.
        let jump = Coverage.jump(from: start.week - 1, to: start.week + 2) { week in
            let note =
                opening == 0
                ? WeekPage.Note(Weeks.week(Int(week.rounded())), state, facts, .british) : nil
            return picture.drawing(
                start.with(.week, week),
                in: room,
                note,
                width: Ruler.width(of:_:),
            )
        }
        #expect(jump == nil)
    }

    @Test(
        arguments: [(Pose.Part.share, 0.0...1), (.settings, 0...1), (.hours, 40...70)],
        0..<2,
    )
    func `nothing jumps while the days on site or the settings open or the strip gets higher`(
        way: (part: Pose.Part, values: ClosedRange<Double>),
        seed: Int,
    ) throws {
        var dice = Dice(seed)
        let (scenario, room) = (try Scenario.invented(seed), room(&dice))
        let (picture, note) = (scenario.weekPicture(), scenario.week().note)
        let jump = Coverage.jump(from: 0, to: 1) { part in
            let pose = Pose.resting().with(way.part, way.values.value(at: part))
            return picture.drawing(pose, in: room, note, width: Ruler.width(of:_:))
        }
        #expect(jump == nil)
    }

    @Test(arguments: 0..<40)
    func `on the way no two blocks share a place, and none leaves the space of the week`(
        seed: Int
    ) throws {
        var dice = Dice(seed)
        let (scenario, room) = (try Scenario.invented(seed), room(&dice))
        let picture = scenario.weekPicture()
        // The strip is as high as the longest week, and so is the line.
        let longest = Pose.resting().with(.hours, max(scenario.times()?.column.hours ?? 0, 45))
        for step in 0...40 {
            let pose = longest.with(.opening, Double(step) / 40)
            let blocks = picture.drawing(pose, in: room, nil, width: Ruler.width(of:_:)).blocks
            for (index, block) in blocks.enumerated() {
                // An event of a minute is wider than it is long, so it takes a point of the margin.
                #expect(block.left >= 18.5 && block.right <= room.size.width - 18.5)
                #expect(block.top > room.rest.headline && block.bottom < room.heights(pose).month)
                #expect(blocks.dropFirst(index + 1).allSatisfy { block.overlap(with: $0) < 2.4 })
            }
        }
    }

    @Test(arguments: 0..<40, [0.0, 1])
    func `at rest every text has a room of its own`(seed: Int, opening: Double) throws {
        var dice = Dice(seed)
        let (scenario, room) = (try Scenario.invented(seed), room(&dice))
        let rooms = scenario.drawing(opening: opening, in: room).marks.compactMap(\.label?.room)
        for (index, one) in rooms.enumerated() {
            #expect(rooms.dropFirst(index + 1).allSatisfy { one.overlap(with: $0) <= 0 })
        }
    }
}
