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
    private func scale(_ window: Size, _ open: Place.Open?, away: Double = 0) -> (StripScale, Int) {
        let room = Room.window(window)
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
        for away in [0.0, 3] {
            let (scale, week) = scale(window, open, away: away)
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

    @Test(arguments: windows, opens)
    func `in a year as well a line has ends that are seen, and they stay clear of the glass`(
        window: Size,
        open: Place.Open?,
    ) throws {
        let (scale, week) = scale(window, open)
        let look = try #require(TargetLook(40, of: 36, in: week, on: scale))
        let day = try #require(look.days.first?.block)
        #expect(day.left - look.side == 0.5)
        #expect((1.5...3).contains(look.side - look.end))
        let shape = RunnerShape(on: scale)
        let end = Bend(shape, on: scale).seen(Spot(left: look.end, top: look.line.line[0].top))
        #expect(end.left > shape.box.left + 2)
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
            #expect((0.5...2).contains(near.side - near.end))
            let look = try #require(TargetLook(32, of: 36, in: week + 3, on: scale))
            #expect(abs(look.thickness(on: scale.pixels) - 2) < 0.01)
        }
    }
}
