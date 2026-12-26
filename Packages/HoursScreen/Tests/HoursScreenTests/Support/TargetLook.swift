@testable import HoursScreen

/// The line at the target of a week with its days, as both lie on the pixels of a screen.
struct TargetLook {
    let line: Mark
    let spaces: [Mark]
    let days: [Mark]

    /// How far the line reaches to the left.
    var end: Double { line.line[0].left }
    /// How far the space of the days reaches there where nothing of the line shines through.
    var side: Double {
        spaces.filter { $0.opacity == 1 }.compactMap(\.block?.left).min() ?? .infinity
    }

    /// What stays free between the line and the highest day.
    var air: Double {
        let foot = line.line[0].top + (line.weight ?? 0).half
        return (days.compactMap(\.block?.top).min() ?? .infinity) - foot
    }

    /// Creates the look of a week with some hours on site on its Monday, or nil without a line.
    init?(_ hours: Double, of target: Double, in week: Int, on scale: StripScale) {
        let column = WeekColumn.of([(hours, .onSite)], target: target)
        let picture = ColumnPicture(
            column: column,
            number: week,
            scale: scale,
            nearness: Nearness(on: scale, isOnGlass: false, pointed: [:]),
        )
        let weeks = ChangingWeeks(now: [week: column], past: [:], part: 1, lastPart: 1)
        let marks = TargetPicture(columns: weeks, scale: scale)
            .marks(of: week, behind: [.init(picture)], seen: 1)
            .map { $0.sharp(on: scale.pixels) }
        guard let first = marks.first else { return nil }
        line = first
        spaces = Array(marks.dropFirst())
        days = picture.marks().map { $0.sharp(on: scale.pixels) }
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
