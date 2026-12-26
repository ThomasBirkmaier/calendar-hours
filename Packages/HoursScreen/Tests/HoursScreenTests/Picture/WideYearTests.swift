import HoursCore
import Testing

@testable import HoursScreen

/// A year on the strip of a window that has room for its days.
struct WideYearTests {
    /// Five days of 8 h, of which two at home, in each week of 2026 and beside it.
    private static let days = WeekColumn.of([
        (8, .onSite), (8, .home), (8, .onSite), (8, .home), (8, .onSite),
    ])
    private static let year = Weeks.touching(Period(.year, containing: Day(14, 10, 2_026)))

    /// Returns the scale of a year in a window, with the cursor on a week of it.
    private func scale(_ width: Double, _ open: Place.Open = .hours(.year), at way: Double = 0)
        -> StripScale
    {
        let room = Room.window(width)
        let pose = Pose.resting(open, in: room.arrangement)
        let week = pose.with(.week, pose.week + way)
        let day = Day(14, 10, 2_026)
        return StripScale(week, telling: day, in: room.stripSpace(week), on: room.pixels)
    }

    /// Returns the blocks of a week beside the glass, on the pixels of the display.
    private func blocks(of week: Int, on scale: StripScale) -> [Box] {
        ColumnPicture(
            column: Self.days,
            number: week,
            scale: scale,
            nearness: Nearness(on: scale, isOnGlass: false, pointed: [:]),
        )
        .marks()
        .filter { $0.opacity > 0 }
        .compactMap { $0.sharp(on: scale.pixels).block }
        .sorted { $0.top > $1.top }
    }

    @Test(arguments: [
        (830.0, 2), (844, 5), (860, 5), (1_120, 5), (2_560, 5),
    ])
    func `a week keeps its days from a width of 15 on, else it is one bar`(
        width: Double,
        count: Int,
    ) {
        let scale = scale(width)
        #expect((scale.width >= 15) == (count == 5))
        #expect(blocks(of: Self.year.lowerBound, on: scale).count == count)
    }

    @Test(arguments: [844.0, 900, 1_120, 1_512, 2_560])
    func `all gaps between days have as many pixels, and all days are equally wide`(
        width: Double
    ) {
        let scale = scale(width)
        let weeks = Self.year.map { blocks(of: $0, on: scale) }
        let gaps = weeks.flatMap { zip($0, $0.dropFirst()).map { $0.top - $1.bottom } }
        #expect(gaps.count == 53 * 4 && gaps.allSatisfy { $0 >= 0.5 && $0 == gaps[0] })
        let widths = weeks.flatMap(\.self).map(\.width)
        #expect(widths.allSatisfy { abs($0 - widths[0]) < 1e-9 })
    }

    @Test
    func `a day at home keeps its height in the grid, and no date stands there`() {
        let scale = scale(2_560, .attendance(.year))
        let blocks = blocks(of: Self.year.lowerBound + 3, on: scale)
        #expect(blocks.count == 5 && blocks.allSatisfy { $0.height == blocks[0].height })
        let weeks = Dictionary(uniqueKeysWithValues: Self.year.map { ($0, Self.days) })
        let picture = StripPicture(weeks, today: Day(14, 10, 2_026))
        #expect(scale.width > 35 && picture.labels(on: scale).allSatisfy { $0.opacity == 0 })
    }

    @Test
    func `each week of the year has a line at its own target, and no week beside it has one`() {
        let targets = Dictionary(
            uniqueKeysWithValues: (Self.year.lowerBound - 2...Self.year.upperBound + 2)
                .map { ($0, $0.isMultiple(of: 2) ? 36.0 : 28) }
        )
        let weeks = targets.mapValues { WeekColumn.of([(8, .onSite)], target: $0) }
        let scale = scale(1_120)
        let lines = StripPicture(weeks, today: Day(14, 10, 2_026)).marks(on: scale)
            .filter { $0.weight == 1 && [.soft, .ink].contains($0.tone) }
        #expect(lines.count == Self.year.count && lines.allSatisfy { $0.opacity == 1 })
        for (week, line) in zip(Self.year, lines) {
            let level = scale.base - scale.height(of: targets[week] ?? 0)
            #expect(line.line.allSatisfy { abs($0.top - level) <= 0.5 })
            // It is as wide as the days, but for the week that is read.
            let isRead = week == scale.pose.nearestWeek
            let width = line.line[1].left - line.line[0].left
            #expect(isRead ? width > scale.columnWidth : abs(width - scale.columnWidth) < 1e-6)
            #expect(line.tone == (isRead ? .ink : .soft) && line.blend == nil)
        }
    }

    @Test
    func `long lines part the months of the year`() {
        let scale = scale(1_120)
        let lines = TickPicture(scale: scale).marks(of: scale.visible)
            .filter { $0.opacity > 0 && ($0.line.last?.top ?? 0) == scale.base + 43 }
        // January begins at the edge of the year, and the one after it is no month of it.
        #expect(lines.count == 11 && lines.allSatisfy { $0.opacity == 1 })
    }

    @Test(arguments: [(700.0, 4.5), (1_120, 4.1), (1_512, 3.6), (2_560, 3.6)])
    func `the weeks beside the glass make room for it, each one less than the one before`(
        width: Double,
        most: Double,
    ) {
        let scale = scale(width)
        let ways = (0...10)
            .map { way in
                [-1.0, 1]
                    .map { side in
                        let place = scale.middle(of: scale.pose.nearestWeek + Int(side) * way)
                        return side * (place - scale.cursor) - Double(way) * scale.width
                    }
            }
        #expect(ways.allSatisfy { abs($0[0] - $0[1]) < 1e-9 } && ways[0] == [0, 0])
        #expect(abs(ways[1][0] - most) < 0.05)
        for (number, way) in ways.enumerated().dropFirst() {
            #expect(abs(way[0] - ways[1][0] * max(9 - Double(number), 0) / 8) < 1e-9)
        }
        // The glass meets no day of another week.
        let glass = RunnerShape(on: scale).box
        let next = scale.middle(of: scale.pose.nearestWeek + 1) - scale.columnWidth / 2
        #expect(glass.right < next)
    }

    @Test(arguments: [700.0, 1_120, 2_560], [0.0, 0.3, 0.5])
    func `each point belongs to the week whose middle is nearest`(width: Double, way: Double) {
        let scale = scale(width, at: way)
        let middles = Self.year.map(scale.middle(of:))
        #expect(zip(middles, middles.dropFirst()).allSatisfy(<))
        for point in stride(from: middles[0], through: middles[52], by: 1.7) {
            let nearest = middles.map { abs($0 - point) }.min()
            #expect(abs(scale.middle(of: scale.week(at: point)) - point) == nearest)
        }
    }
}
