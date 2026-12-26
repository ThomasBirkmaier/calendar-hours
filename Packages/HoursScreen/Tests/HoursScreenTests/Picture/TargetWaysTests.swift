import Testing

@testable import HoursScreen

/// The line at the target of a week and the space that its days keep free, in every frame of the
/// ways on which they change.
struct TargetWaysTests {
    /// The marks of a week as they lie on the pixels of a screen.
    private struct Look {
        let line: Mark
        let spaces: [Mark]
        let days: [Mark]

        /// How far the line reaches to the left.
        var end: Double { line.line[0].left }
        /// How far the space of the days reaches there where nothing of the line shines through.
        var side: Double {
            spaces.filter { $0.opacity == 1 }.compactMap(\.block?.left).min() ?? .infinity
        }

        /// Returns how much is seen of the line in front of its days, from 0 to its thickness.
        func thickness(on screen: Pixels) -> Double {
            let (middle, width) = (line.line[0].top, line.weight ?? 0)
            let rows = stride(from: 0.5, to: width * screen.density, by: 1)
                .map { middle - width / 2 + $0 / screen.density }
            return rows.reduce(0) { sum, row in
                let covers = (spaces + days).filter { ($0.block?.top ?? .infinity) < row }
                return sum + covers.reduce(line.opacity) { $0 * (1 - $1.opacity) }
            }
        }
    }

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

    /// Returns the look of a week with some hours on site on its Monday, or nil without a line.
    private func look(_ hours: Double, of target: Double, on scale: StripScale) -> Look? {
        let column = WeekColumn.of([(hours, .onSite)], target: target)
        let picture = ColumnPicture(
            column: column,
            number: Self.week,
            scale: scale,
            nearness: Nearness(scale.pose, isOnGlass: false),
        )
        let weeks = ChangingWeeks(now: [Self.week: column], past: [:], part: 1, lastPart: 1)
        let marks = TargetPicture(columns: weeks, scale: scale)
            .marks(of: Self.week, behind: [.init(picture)], seen: 1)
            .map { $0.sharp(on: scale.pixels) }
        let days = picture.marks().map { $0.sharp(on: scale.pixels) }
        return marks.first.map { Look(line: $0, spaces: Array(marks.dropFirst()), days: days) }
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
}
