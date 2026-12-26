import HoursCore
import Testing

@testable import HoursScreen

/// The line at the target of a week in a window that has room for all.
struct WideTargetTests {
    private static let windows = [
        Size(width: 700, height: 700), Size(width: 860, height: 600),
        Size(width: 1_120, height: 720),
        Size(width: 1_512, height: 944), Size(width: 2_560, height: 1_400),
    ]
    private static let opens = [nil, Place.Open.hours(.month), .hours(.year)]

    /// Returns the scale of the strip some weeks beside the present one, and the number of this.
    private func scale(
        _ window: Size,
        _ open: Place.Open?,
        away: Double = 0,
        density: Double = 2,
    ) -> (StripScale, Int) {
        let room = Room.window(window, density: density)
        let pose = Pose.resting(open, in: room.arrangement)
        let beside = pose.with(.week, pose.week - away)
        let day = Day(14, 10, 2_026)
        let scale = StripScale(beside, telling: day, in: room.stripSpace(beside), on: room.pixels)
        return (scale, pose.nearestWeek)
    }

    @Test(arguments: windows, opens)
    func `a line above a week has a pixel of air, and none is seen behind a week with its target`(
        window: Size,
        open: Place.Open?,
    ) throws {
        for (away, density) in [(0.0, 1.0), (3, 1), (0, 2), (3, 2)] {
            let (scale, week) = scale(window, open, away: away, density: density)
            for target in stride(from: 30.0, to: 33, by: 0.1) {
                // The first of them is just enough for the figures to differ.
                for missing in [0.051, 0.1, 0.3, 0.6, 4] {
                    let hours = target - missing
                    let look = try #require(TargetLook(hours, of: target, in: week, on: scale))
                    let foot = look.line.line[0].top + (look.line.weight ?? 0) / 2
                    let day = try #require(look.days.compactMap(\.block?.top).min())
                    #expect((day - foot) * scale.pixels.density > 0.99)
                    #expect(look.thickness(on: scale.pixels) > 0.99)
                }
                let look = try #require(TargetLook(target, of: target, in: week, on: scale))
                #expect(look.thickness(on: scale.pixels) == 0)
                #expect(away == 0 || look.end == look.side)
            }
        }
    }

    @Test(arguments: [1.0, 2, 3], opens)
    func `a line stays as thick and clear of its days wherever the strip stands`(
        density: Double,
        open: Place.Open?,
    ) throws {
        // The strip is as high in all of these windows.
        let places = stride(from: 1_400.0, to: 1_402, by: 0.07)
            .map { scale(Size(width: 2_560, height: $0), open, density: density) }
        #expect(places.allSatisfy { abs($0.0.frame.height - places[0].0.frame.height) < 1e-6 })
        for missing in [0.051, 0.1, 0.17, 0.25, 0.3] {
            let looks = try places.map { scale, week in
                try #require(TargetLook(36 - missing, of: 36, in: week, on: scale))
            }
            #expect(looks.allSatisfy { $0.line.weight == looks[0].line.weight })
            #expect(looks.allSatisfy { $0.air * density > 0.99 })
        }
    }

    @Test(arguments: windows, opens)
    func `in a year as well a line has ends that are seen beside its days`(
        window: Size,
        open: Place.Open?,
    ) throws {
        let (scale, week) = scale(window, open)
        let look = try #require(TargetLook(40, of: 36, in: week, on: scale))
        let day = try #require(look.days.first?.block)
        #expect(day.left - look.side == 0.5)
        #expect((1.5...3).contains(look.side - look.end))
    }

    @Test(arguments: opens)
    func `the space of the days goes round the small corners of a short one`(
        open: Place.Open?
    ) throws {
        let scale = Room.window(1_512).scale(open)
        let days = WeekColumn.of([(0.5, .home), (35.5, .onSite)])
        let marks = StripPicture([scale.pose.nearestWeek: days], today: Day(14, 10, 2_026))
            .marks(on: scale)
        let day = try #require(marks.first { $0.tone == .homeAway }?.corners?.upper)
        let space = try #require(marks.first { $0.tone == .open }?.corners?.upper)
        #expect(day < scale.columnRadius && space <= day + 0.51)
    }

    @Test(arguments: [0.0, 1], [true, false])
    func `the ends are seen beside the ring and clear of the glass in every page`(
        grasp: Double,
        isBent: Bool,
    ) throws {
        // A page gets as narrow as this before it is a column.
        for width in stride(from: 664.0, through: 860, by: 2) {
            let room = Room.window(width).following(.window(860))
            let scale = room.scale(.hours(.year), grasp: grasp)
            let week = [scale.pose.nearestWeek: WeekColumn.of([(40, .onSite)])]
            let marks = StripPicture(week, today: Day(14, 10, 2_026))
                .runner(on: scale, isBent: isBent).marks
            let ends = try #require(marks.first { $0.tone == .ink }?.line.map(\.left))
            // What stays free around the days and around the ring hides the line between its ends.
            let hidden = marks.filter { $0.tone == .open && $0.weight == nil }.map(\.bounds)
            let seen = [
                (hidden.map(\.left).min() ?? 0) - ends[0],
                ends[1] - (hidden.map(\.right).max() ?? .infinity),
            ]
            #expect(seen.allSatisfy { $0 > 1.25 }, "\(width) \(seen)")
            // Without a bend they go to the nearest pixel.
            let clear = isBent ? 1.99 : 1.74
            let glass = RunnerShape(on: scale).box
            #expect(min(ends[0] - glass.left, glass.right - ends[1]) > clear, "\(width) \(ends)")
        }
    }

    @Test(arguments: [1.0, 2, 3])
    func `the ends keep a pixel clear of the days also where a rim begins between them`(
        density: Double
    ) throws {
        for (width, open) in stride(from: 480.0, through: 1_600, by: 20)
            .flatMap({ width in Self.opens.map { (width, $0) } })
        {
            let scale = Room.window(Size(width: width, height: 720), density: density).scale(open)
            let week = [scale.pose.nearestWeek: WeekColumn.of([(40, .onSite)])]
            let marks = StripPicture(week, today: Day(14, 10, 2_026)).runner(on: scale).marks
            let day = try #require(marks.first { $0.tone == .site }).bounds
            let space = try #require(marks.first { $0.tone == .open }).bounds
            let ends = try #require(marks.first { $0.tone == .ink }?.line.map(\.left))
            let isBeside = ends[0] < day.left - 0.1
            let air = min(day.left - space.left, space.right - day.right)
            #expect(!isBeside || air * density > 0.99, "\(width) \(air)")
        }
    }

    @Test(arguments: [1.0, 2])
    func `the ring goes up with a line that days would touch`(density: Double) throws {
        let room = Room(
            size: Size(width: 1_120, height: 668),
            density: density,
            hasTitleBar: true,
        )
        let scale = room.scale(nil)
        for target in stride(from: 30.0, to: 33, by: 0.1) {
            for missing in [0.0, 0.051, 0.1, 0.2, 0.3, 4] {
                let column = WeekColumn.of([(target - missing, .onSite)], target: target)
                let runner = StripPicture(
                    [scale.pose.nearestWeek: column],
                    today: Day(14, 10, 2_026),
                )
                .runner(on: scale)
                let line = try #require(runner.marks.first { $0.tone == .ink }?.line.first?.top)
                let ring = try #require(runner.cursor.compactMap(\.dot).first?.top)
                #expect(abs(line - ring) < 1e-6)
            }
        }
    }

    @Test
    func `while the days of a year give way to bars, a line keeps its thickness, air and ends`()
        throws
    {
        for width in stride(from: 836.0, through: 850, by: 1) {
            let (scale, week) = scale(Size(width: width, height: 720), .hours(.year))
            let near = try #require(TargetLook(40, of: 36, in: week, on: scale))
            // Both are seen for a few of these widths, and less is kept free beside a pale bar.
            let days = near.days.filter { $0.opacity > 0.2 }.compactMap(\.block?.left)
            #expect((0.5...1.5).contains((days.min() ?? 0) - near.side))
            #expect((0.5...2.5).contains(near.side - near.end))
            let look = try #require(TargetLook(32, of: 36, in: week + 3, on: scale))
            #expect(abs(look.thickness(on: scale.pixels) - 2) < 0.01)
        }
    }
}
