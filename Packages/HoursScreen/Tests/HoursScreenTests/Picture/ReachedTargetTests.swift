import HoursCore
import Testing

@testable import HoursScreen

/// The line of the week that is read, while a change lets the week reach its target or miss it.
struct ReachedTargetTests {
    /// Where the line and the ring are on a display, in points.
    private struct Look {
        /// The upper edge of the line and its thickness.
        let upper: Double
        let thick: Double
        /// The middle of the ring.
        let ring: Double

        var offset: Double { abs(upper + thick.half - ring) }

        init(_ glass: Runner) throws {
            let line = try #require(glass.marks.first { $0.tone == .ink && $0.weight != nil })
            let middle = try #require(line.line.first?.top)
            thick = try #require(line.weight)
            upper = middle - thick.half
            ring = try #require(glass.cursor.compactMap(\.dot).first?.top)
        }

        /// Returns the longest way that something has gone since another look.
        func way(from last: Self) -> Double {
            [upper - last.upper, thick - last.thick, ring - last.ring].map(abs).max() ?? 0
        }
    }

    /// The strips of a phone, the lower one below the titles of work as well, and of a window on a
    /// display with some pixels in a point.
    private static func scales(_ density: Double) -> [StripScale] {
        let phone = Room(size: Size(width: 402, height: 778), density: density)
        let size = Size(width: 1_120, height: 668)
        let window = Room(size: size, density: density, hasTitleBar: true)
        return [phone.scale(nil), phone.scale(.work(.month)), window.scale(nil)]
    }

    /// Returns how far something goes from each look to the next one.
    private static func steps(_ looks: [Look], _ place: (Look) -> Double) -> [Double] {
        zip(looks, looks.dropFirst()).map { place($1) - place($0) }
    }

    /// Returns how often something that grows begins to shrink, or the other way round.
    private static func turns(_ looks: [Look], _ size: (Look) -> Double) -> Int {
        let ways = steps(looks, size).filter { abs($0) > 1e-6 }.map { $0 > 0 }
        return zip(ways, ways.dropFirst()).filter { $0 != $1 }.count
    }

    /// Draws the change from some hours to others, by default with a target of 36, on a strip at
    /// rest.
    ///
    /// - Returns: The glass at each step of the change, about as many as a display shows.
    private func change(
        from last: Double,
        to next: Double,
        on scale: StripScale,
        of targets: (Double, Double) = (36, 36),
    ) -> [Runner] {
        let pictures = [(last, targets.0), (next, targets.1)]
            .map { hours, target in
                let column = WeekColumn.of([(hours, .onSite)], target: target)
                let week = [scale.pose.nearestWeek: column]
                return StripPicture(week, today: Day(14, 10, 2_026))
            }
        let picture = pictures[1].replacing(pictures[0], on: scale)
        return stride(from: 0.0, through: 1, by: 0.04)
            .map { part in
                let pose = scale.pose.with(.renewal, part).with(.lastRenewal, 1)
                let moment = StripScale(
                    pose,
                    telling: scale.day,
                    in: scale.space,
                    on: scale.pixels,
                )
                return picture.runner(on: moment, isBent: false)
            }
    }

    @Test(arguments: [1.0, 2, 3], [(35.9, 36.0), (35.6, 36.5), (30, 36), (35, 36.4)])
    func `line and ring take no leap`(density: Double, hours: (Double, Double)) throws {
        for scale in Self.scales(density) {
            for (start, end) in [hours, (hours.1, hours.0)] {
                let looks = try change(from: start, to: end, on: scale).map(Look.init)
                let ways = zip(looks, looks.dropFirst()).map { $1.way(from: $0) * density }
                #expect(ways.allSatisfy { $0 < 1.01 })
                // Only the line goes from pixel to pixel.
                #expect(looks.allSatisfy { $0.offset * density < 0.76 })
                #expect(looks[0].offset < 1e-6 && looks[looks.count - 1].offset < 1e-6)
            }
        }
    }

    @Test(
        arguments: [1.0, 2, 3],
        [(0.03, 0.03), (0.08, 0.08), (0.17, 0.17), (0.03, 0.08), (0.08, 0.03)],
    )
    func `line and ring do not tremble while the hours change with the target`(
        density: Double,
        missing: (Double, Double),
    ) throws {
        // An hour less to work. The figures call the week reached when 0.03 of an hour is missing.
        let (last, next) = (40 - missing.0, 39 - missing.1)
        for scale in Self.scales(density) {
            for looks in try [
                change(from: last, to: next, on: scale, of: (40, 39)).map(Look.init),
                change(from: next, to: last, on: scale, of: (39, 40)).map(Look.init).reversed(),
            ] {
                #expect(Self.steps(looks, \.thick).allSatisfy { abs($0) * density < 1.01 })
                #expect(Self.turns(looks, \.thick) == 0)
                #expect(Self.steps(looks, \.ring).allSatisfy { $0 * density > -0.1 })
            }
        }
    }

    @Test(arguments: [1.0, 2, 3], [27.2, 34.1, 36])
    func `a line gets thinner and whole again at most once`(density: Double, target: Double) throws
    {
        for scale in Self.scales(density) {
            for missing in stride(from: 0.06, to: 0.4, by: 0.034) {
                for more in [0, 0.07, 1.8] {
                    let looks = try change(
                        from: target - missing,
                        to: target + more,
                        on: scale,
                        of: (target, target),
                    )
                    .map(Look.init)
                    #expect(Self.turns(looks, \.thick) <= 1)
                }
            }
        }
    }

    @Test(arguments: [1.0, 2, 3], [(0, 0.1), (0.03, 0.08), (0, 0.2), (-0.1, 0.06)])
    func `the line above the days comes or goes once and never touches them`(
        density: Double,
        missing: (Double, Double),
    ) throws {
        // An hour less to work, or more. Only one of both weeks reaches its target.
        let (last, next) = (40 - missing.0, 39 - missing.1)
        for scale in Self.scales(density) {
            for change in [
                change(from: last, to: next, on: scale, of: (40, 39)),
                change(from: next, to: last, on: scale, of: (39, 40)),
            ] {
                let gaps = try change.map { glass in
                    let look = try Look(glass)
                    let day = try #require(glass.marks.first { $0.tone == .site }?.block)
                    let space = try #require(glass.marks.first { $0.tone == .open }?.block)
                    return (seen: space.top - look.upper, clear: day.top - space.top)
                }
                let isSeen = gaps.map { $0.seen * density > 0.5 }
                #expect(zip(isSeen, isSeen.dropFirst()).filter { $0 != $1 }.count == 1)
                #expect(gaps.allSatisfy { $0.clear * density > 0.99 })
            }
        }
    }

    @Test(arguments: [1.0, 2, 3], [(35.9, 36.0), (35.6, 36.5), (30, 36), (35, 36.4)])
    func `the days keep a pixel clear of the line`(density: Double, hours: (Double, Double)) throws
    {
        for scale in Self.scales(density) {
            for glass in change(from: hours.0, to: hours.1, on: scale) {
                let look = try Look(glass)
                let day = try #require(glass.marks.first { $0.tone == .site }?.block)
                let space = try #require(glass.marks.first { $0.tone == .open }?.block)
                let foot = look.upper + look.thick
                #expect((day.top - min(foot, space.top)) * density > 0.99)
                let isBeside = (day.top - foot) * density < 0.99
                #expect(!isBeside || (day.left - space.left) * density > 0.99)
            }
        }
    }
}
