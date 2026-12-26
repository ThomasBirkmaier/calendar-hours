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

    /// Draws the change from some hours to others, with a target of 36, on a strip at rest.
    ///
    /// - Returns: The glass at each step of the change, about as many as a display shows.
    private func change(from last: Double, to next: Double, on scale: StripScale) -> [Runner] {
        let pictures = [last, next]
            .map { hours in
                let week = [scale.pose.nearestWeek: WeekColumn.of([(hours, .onSite)])]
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
