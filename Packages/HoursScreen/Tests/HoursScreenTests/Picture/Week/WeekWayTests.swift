import HoursCore
import Testing

@testable import HoursScreen

/// What is true of every week, everywhere on its way.
struct WeekWayTests {
    private let monday = Day(12, 10, 2_026)

    /// Returns a room of any size in which the picture has its place.
    ///
    /// Its pixels are so fine that nothing jumps from one to the next one.
    private func room(_ dice: inout Dice) -> Room {
        let size = Size(
            width: Double.random(in: 375...1_400, using: &dice),
            height: Double.random(in: 640...1_000, using: &dice),
        )
        let large = Room(
            size: size,
            text: Double.random(in: 0.8...1.5, using: &dice),
            density: 60,
        )
        return large.fits ? large : Room(size: size, density: 60)
    }

    @Test(arguments: 0..<2)
    func `nothing jumps while a week opens`(seed: Int) throws {
        var dice = Dice(seed)
        let (scenario, room) = (try Scenario.invented(seed), room(&dice))
        let picture = scenario.weekPicture()
        let facts = scenario.facts
        let jump = Seen.jump(from: 0, to: 1) { part in
            let pose = Pose.resting().with(.opening, part)
            let state = OpenState(
                open: nil,
                below: nil,
                isOnWay: part < 1,
                shownDay: nil,
                showsNote: true,
                showsReasons: part < 0.06,
                openHours: part > 0 ? [.week] : [],
                showsRates: false,
                standingDays: nil,
            )
            let note = WeekPage.Note(Period(.week, containing: monday), state, facts, .british)
            return picture.drawing(pose, in: room, note, width: Ruler.width(of:_:))
        }
        #expect(jump == nil)
    }

    /// Returns a place on the way between two weeks at which something jumps while their days open.
    private func jump(opening way: ClosedRange<Double>, at week: Double, _ seed: Int) throws
        -> Double?
    {
        var dice = Dice(seed)
        let (scenario, room) = (try Scenario.invented(seed, weeks: 2), room(&dice))
        let picture = scenario.weekPicture(monday, monday.advanced(by: 7))
        let start = Pose.resting()
        return Seen.jump(from: way.lowerBound, to: way.upperBound) { part in
            let pose = start.with(.week, start.week + week).with(.opening, part)
            return picture.drawing(pose, in: room, nil, width: Ruler.width(of:_:))
        }
    }

    @Test(arguments: [(0, 0.7, 0.0...1), (10, 0.3, 0.4...1)])
    func `nothing jumps while the days open between two weeks`(
        seed: Int,
        week: Double,
        way: ClosedRange<Double>,
    ) throws {
        #expect(try jump(opening: way, at: week, seed) == nil)
    }

    @Test(arguments: [(19, 0.3, 0.25...0.3), (15, 0.5, 0.5...0.55)])
    func `a day falls apart evenly that ends with events narrower than its round corners`(
        seed: Int,
        week: Double,
        way: ClosedRange<Double>,
    ) throws {
        #expect(try jump(opening: way, at: week, seed) == nil)
    }

    /// Returns a place on the way from week to week at which something jumps.
    private func jump(at opening: Double, from first: Double, to last: Double, _ seed: Int) throws
        -> Double?
    {
        var dice = Dice(seed)
        let (scenario, room) = (try Scenario.invented(seed, weeks: 2), room(&dice))
        let picture = scenario.weekPicture(monday, monday.advanced(by: 7))
        let start = Pose.resting().with(.opening, opening)
        let state = scenario.state(nil)
        let facts = scenario.facts
        return Seen.jump(from: start.week + first, to: start.week + last) { week in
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
    }

    /// At 0.4 the days are just about to spread.
    ///
    /// Beside the weeks lie others that have not been read.
    @Test(arguments: [(0, 0, -1.0...1), (14, 0.4, 1...2), (23, 0.4, 0...1)])
    func `nothing jumps from one closed week to another`(
        seed: Int,
        opening: Double,
        way: ClosedRange<Double>,
    ) throws {
        #expect(try jump(at: opening, from: way.lowerBound, to: way.upperBound, seed) == nil)
    }

    @Test(arguments: [(11, 0.7, 0.0...1), (8, 1, 0...1), (8, 1, -1...0)])
    func `nothing jumps from one open week to another`(
        seed: Int,
        opening: Double,
        way: ClosedRange<Double>,
    ) throws {
        #expect(try jump(at: opening, from: way.lowerBound, to: way.upperBound, seed) == nil)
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
        let jump = Seen.jump(from: 0, to: 1) { part in
            let pose = Pose.resting().with(way.part, way.values.value(at: part))
            return picture.drawing(pose, in: room, note, width: Ruler.width(of:_:))
        }
        #expect(jump == nil)
    }

    /// Two parts of the day that touch are drawn as one form with an empty one inside.
    @Test
    func `the days at home stay empty inside while the settings go from the opened week`() throws {
        var scenario = Scenario()
        scenario.add("Focus", on: monday, at(8)..<at(12))
        scenario.add("Review", on: monday, at(12, 1)..<at(16))
        let (picture, open) = (scenario.weekPicture(), Pose.resting().with(.opening, 1))
        let drawing = { (part: Double) in
            picture.drawing(
                open.with(.settings, part),
                in: .usual,
                nil,
                width: Ruler.width(of:_:),
            )
        }
        #expect(Seen.jump(from: 0, to: 1, drawing) == nil)
        for step in 0..<14 {
            let marks = drawing(Double(step) / 100)
            let block = try #require(marks.blocks.first)
            // Beside the name of the event, where no line of an hour stands.
            let inside = Box(left: block.left + 6, top: block.level - 2, width: 8, height: 4)
            var sheet = Sheet(inside, square: 1)
            let ground = sheet
            for mark in marks.marks where mark.label == nil {
                mark.shape.map { sheet.lay($0, less: nil, mark.tone.grey, mark.opacity) }
            }
            #expect(sheet.distance(to: ground) < 0.001)
        }
    }

    @Test(arguments: 0..<16)
    func `on the way no two blocks share a place, and none leaves the space of the week`(
        seed: Int
    ) throws {
        var dice = Dice(seed)
        let (scenario, room) = (try Scenario.invented(seed), room(&dice))
        let picture = scenario.weekPicture()
        // The strip is as high as the longest week, and so is the line.
        let longest = Pose.resting().with(.hours, max(scenario.times()?.column.hours ?? 0, 45))
        for step in 0...30 {
            let pose = longest.with(.opening, Double(step) / 30)
            let blocks = picture.drawing(pose, in: room, nil, width: Ruler.width(of:_:)).blocks
            for (index, block) in blocks.enumerated() {
                // An event of a minute is wider than it is long, so it takes a point of the margin.
                #expect(block.left >= 18.5 && block.right <= room.size.width - 18.5)
                #expect(
                    block.top > room.rest.headline && block.bottom < room.heights(pose).month.top
                )
                #expect(blocks.dropFirst(index + 1).allSatisfy { block.overlap(with: $0) < 2.4 })
            }
        }
    }

    @Test(arguments: 0..<8, [0.0, 0.8, 1])
    func `between two weeks no two blocks share a place`(seed: Int, opening: Double) throws {
        var dice = Dice(seed)
        let (scenario, room) = (try Scenario.invented(seed, weeks: 2), room(&dice))
        let picture = scenario.weekPicture(monday, monday.advanced(by: 7))
        let start = Pose.resting().with(.opening, opening)
        for step in 0...12 {
            let pose = start.with(.week, start.week + Double(step) / 12)
            let blocks = picture.drawing(pose, in: room, nil, width: Ruler.width(of:_:)).blocks
            for (index, block) in blocks.enumerated() {
                // A block from home to a place on site is there twice, and an event of a minute is
                // wider than it is long.
                let others = blocks.dropFirst(index + 1).filter { $0 != block }
                #expect(others.allSatisfy { block.overlap(with: $0) < 2.4 })
            }
        }
    }

    @Test(arguments: 0..<30)
    func `at rest every text has a room of its own`(seed: Int) throws {
        var dice = Dice(seed)
        let (scenario, room) = (try Scenario.invented(seed), room(&dice))
        let (picture, note) = (scenario.weekPicture(), scenario.week().note)
        for opening in [0.0, 1] {
            let pose = Pose.resting().with(.opening, opening)
            let drawing = picture.drawing(pose, in: room, note, width: Ruler.width(of:_:))
            let rooms = drawing.marks.compactMap(\.label?.room)
            for (index, one) in rooms.enumerated() {
                #expect(rooms.dropFirst(index + 1).allSatisfy { one.overlap(with: $0) <= 0 })
            }
        }
    }
}
