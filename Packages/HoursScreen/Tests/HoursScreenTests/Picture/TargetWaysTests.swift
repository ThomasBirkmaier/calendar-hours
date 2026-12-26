import HoursCore
import Testing

@testable import HoursScreen

/// The line at the target of a week and the space that its days keep free, in every frame of the
/// ways on which they change.
struct TargetWaysTests {
    /// The number of the week that is drawn.
    private static let week = 10

    /// Returns where the weeks lie when this one is some weeks away from the cursor.
    private func scale(
        on screen: Pixels,
        away: Double = 0,
        zoom: Double = 0,
        share: Double = 0,
        width: Double = 440,
    ) -> StripScale {
        let pose = Pose(
            week: Double(Self.week) - away,
            zoom: zoom,
            share: share,
            hours: 202 / 3.7 - 2.4,
            firstWeek: 0,
            lastWeek: 52,
        )
        return StripScale(pose, width: width, on: screen)
    }

    /// Returns the look of a week with some hours, or nil without a line.
    private func look(_ hours: Double, of target: Double, on scale: StripScale) -> TargetLook? {
        TargetLook(hours, of: target, in: Self.week, on: scale)
    }

    @Test(arguments: [Pixels(density: 2), .sharpest])
    func `from a year into its days each line fades and none goes at once`(screen: Pixels) {
        // About the longest step that a frame of 8 ms takes on this way.
        let shares = stride(from: 0.0, through: 0.48, by: 0.04)
        let step = 0.04 / Design.Target.goes.upperBound
        for missing in [0.3, 0.5, 1, 2, 4, 16] {
            let seen = shares.map { share in
                look(36 - missing, of: 36, on: scale(on: screen, zoom: 5, share: share))?
                    .thickness(on: screen) ?? 0
            }
            let whole = Design.Line.target * screen.density
            #expect(seen[0] >= 1 && seen.last == 0)
            #expect(zip(seen, seen.dropFirst()).allSatisfy { $0 - $1 < whole * step + 0.75 })
        }
    }

    @Test(arguments: [Pixels(density: 2), .sharpest])
    func `a line stays as thick while its days melt into the bar of a year`(screen: Pixels) {
        for missing in [0.051, 0.3, 0.5, 4] {
            let seen = stride(from: 0.9, through: 5, by: 0.1)
                .map { zoom in
                    look(36 - missing, of: 36, on: scale(on: screen, away: 2, zoom: zoom))?
                        .thickness(on: screen) ?? 0
                }
            #expect(seen[0] > 0.99 && seen.allSatisfy { abs($0 - seen[0]) < 0.01 })
        }
    }

    @Test(arguments: [Pixels(density: 2), .sharpest], [Period.Unit.month, .year])
    func `a line gets thinner evenly while the strip makes room for the titles of work`(
        screen: Pixels,
        unit: Period.Unit,
    ) {
        let room = Room(size: Size(width: 375, height: 647), density: screen.density)
        let scales = stride(from: 0.0, through: 1, by: 0.02)
            .map { part in
                let pose = Pose.resting(.hours(unit)).with(.events, part)
                return StripScale(
                    pose,
                    telling: Day(14, 10, 2_026),
                    in: room.stripSpace(pose),
                    on: screen,
                )
            }
        for missing in [0.051, 0.25, 0.5, 4] {
            let looks = scales.compactMap { moment in
                TargetLook(36 - missing, of: 36, in: moment.pose.nearestWeek + 2, on: moment)
            }
            let seen = looks.map { $0.thickness(on: screen) }
            #expect(seen.count == scales.count && seen.allSatisfy { $0 > 0.99 })
            #expect(zip(seen, seen.dropFirst()).allSatisfy { abs($1 - $0) < 1.01 })
            // Half an hour is still seen as more than the smallest miss.
            #expect(missing < 0.5 || seen.last ?? 0 > 1.99)
        }
    }

    @Test(arguments: [Pixels(density: 2), .sharpest], [0.0, 1, 2.5, 4, 5])
    func `a line stays as thick while the days rise past it, also out of a year`(
        screen: Pixels,
        zoom: Double,
    ) throws {
        for missing in [0, 0.1, 0.2, 4] {
            let lines = try stride(from: 0.0, to: 0.44, by: 0.02)
                .map { share in
                    let scale = scale(on: screen, zoom: zoom, share: share)
                    return try #require(look(36 - missing, of: 36, on: scale)).line
                }
            #expect(lines.allSatisfy { $0.weight == lines[0].weight })
            #expect(lines.allSatisfy { $0.line[0].top == lines[0].line[0].top })
        }
    }

    @Test(arguments: [Pixels(density: 1), Pixels(density: 2), .sharpest], [0.0, 1])
    func `a line stays as thick and clear of its days while the strip goes up or down`(
        screen: Pixels,
        zoom: Double,
    ) throws {
        let pose = scale(on: screen, zoom: zoom).pose
        for missing in [0.051, 0.1, 0.17, 0.25, 0.3] {
            let looks = try stride(from: 0.0, to: 2, by: 0.07)
                .map { way in
                    let frame = Box(left: 0, top: 368 + way, width: 440, height: 202)
                    let day = Day(14, 10, 2_026)
                    let scale = StripScale(pose, telling: day, in: frame, on: screen)
                    return try #require(look(36 - missing, of: 36, on: scale))
                }
            #expect(looks.allSatisfy { $0.line.weight == looks[0].line.weight })
            // Line and days still find their pixels by themselves.
            let gaps = looks.map { $0.air * screen.density }
            #expect((gaps.max() ?? 0) - (gaps.min() ?? 0) < 1.01 && gaps.allSatisfy { $0 > 0.99 })
        }
    }

    @Test(arguments: [Pixels(density: 2), .sharpest], [0.0, 1, 5])
    func `a line above a week never stands on its days`(screen: Pixels, zoom: Double) {
        for target in stride(from: 30.0, to: 33, by: 0.1) {
            // The first of them is just enough for the figures to differ.
            for missing in [0.051, 0.1, 0.2, 0.3, 0.6] {
                let look = look(target - missing, of: target, on: scale(on: screen, zoom: zoom))
                let foot = look.map { $0.line.line[0].top + ($0.line.weight ?? 0) / 2 }
                let day = look?.days.compactMap(\.block?.top).min()
                #expect(((day ?? 0) - (foot ?? 0)) * screen.density > 0.99)
            }
        }
    }

    @Test(arguments: [Pixels(density: 2), .sharpest], [0.0, 1])
    func `beside a day the line has a pixel of air or no end`(screen: Pixels, zoom: Double) throws {
        for away in stride(from: 0.0, to: 0.32, by: 0.004) {
            let scale = scale(on: screen, away: away, zoom: zoom)
            let look = try #require(look(40, of: 36, on: scale))
            let day = try #require(look.days.first?.block)
            let (air, end) = (day.left - look.side, look.side - look.end)
            #expect(end * screen.density < 0.01 || air * screen.density > 0.99)
        }
    }

    @Test(arguments: [Pixels(density: 2), .sharpest], [375.0, 1_200])
    func `no end of a line is seen through the bar of a year`(screen: Pixels, width: Double) throws
    {
        // A month swings a little beyond its zoom, and nothing jumps there.
        let sides = try [1, 1.02]
            .map { zoom in
                let scale = scale(on: screen, zoom: zoom, width: width)
                return try #require(look(40, of: 36, on: scale)).side
            }
        #expect(abs(sides[0] - sides[1]) < 1)
        for zoom in stride(from: 1.0, through: 5, by: 0.04) {
            let scale = scale(on: screen, zoom: zoom, width: width)
            let look = try #require(look(40, of: 36, on: scale))
            let bar = try #require(look.days.last?.block)
            let seen = look.side - max(look.end, bar.left)
            #expect(scale.year < 0.15 || seen * screen.density < 0.01)
        }
    }
}
