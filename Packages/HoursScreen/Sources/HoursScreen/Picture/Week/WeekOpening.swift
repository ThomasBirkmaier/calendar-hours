/// The way of the days from the line of the week into rows of their own.
///
/// The days come loose one after the other, the last one first, like the slats of a blind. A day
/// first drops clear of the line and then goes sideways, so two days never share a place.
struct WeekOpening: Hashable {
    /// Where a day is on its way.
    struct Position: Hashable {
        /// The height of its middle.
        let level: Double
        /// How far it is on the way down on which it comes clear of the others in the line, from 0
        /// to 1.
        let loose: Double
        /// How far it has gone from its place in the line to its times of day, from 0 to 1.
        let sideways: Double
    }

    /// The middle of the line.
    let line: Double
    /// The upper edge of the first row.
    let top: Double
    /// The height of a whole row.
    let row: Double
    /// How much of a row each day has, from 0 to 1.
    ///
    /// A day at the weekend that only one of two weeks shows has a part of one on the way between
    /// both.
    let days: [Double]
    /// The height of a block in a whole row.
    let block: Double
    /// How far the middles of two days are apart when they are clear of each other.
    let clear: Double

    /// The middle of a whole last row, which is the way of the finger.
    private var end: Double { bottom - row.half }

    /// The lower edge of the last row.
    var bottom: Double { top + days.reduce(0, +) * row }

    /// Returns the height of the row of a day.
    func height(of index: Int) -> Double { row * days[index] }

    /// Returns the height of a block in the row of a day, which also in a low one stays clear of
    /// the lines above and below.
    func block(of index: Int) -> Double {
        min(block, max(height(of: index) - Design.Opening.gap, 0))
    }

    /// Returns the middle of the row of a day.
    func middle(of index: Int) -> Double {
        top + days.prefix(index).reduce(0, +) * row + height(of: index).half
    }

    /// Returns where a day is after a part of the way.
    func position(of index: Int, after part: Double) -> Position {
        let free = (middle(of: index) - line)
            .part(of: clear...clear + Design.Opening.lateGoes)
        guard free < 1 else { return slat(index, part) }
        let late = lateDay(index, part)
        guard free > 0 else { return late }
        // While the rows get lower for another week, a day can change from one way to the other.
        let slat = slat(index, part)
        return Position(
            level: late.level.mixed(with: slat.level, free),
            loose: late.loose.mixed(with: slat.loose, free),
            sideways: late.sideways.mixed(with: slat.sideways, free),
        )
    }

    /// Returns where a day is that comes loose when the days after it are far enough down.
    private func slat(_ index: Int, _ part: Double) -> Position {
        let (middle, fall) = (middle(of: index), part.part(of: 0...Design.Opening.falling))
        // The rows below this one are on their way first.
        let below = end - middle
        let lowest = line.mixed(with: end, fall)
        // It leaves the line in the first part of its way and spreads as soon as it is clear.
        let speed = Design.Opening.falling / (end - line)
        let loose = speed * max(below, 0)...speed * (max(below, 0) + clear)
        // A last row that is only partly there lies below the end, but every day starts in the
        // line.
        let level = below < 0 ? line.mixed(with: middle, fall) : max(line, lowest - below)
        return Position(
            level: level,
            loose: part.part(of: loose),
            sideways: spread(part, from: loose.upperBound),
        )
    }

    /// Returns where a day is whose row lies so close to the line that it is never clear of it.
    ///
    /// It spreads last, when no other day is left in the line.
    private func lateDay(_ index: Int, _ part: Double) -> Position {
        let goal = middle(of: index)
        let level = line.mixed(with: goal, part.part(of: Design.Opening.lateFall).eased)
        let alone = Design.Opening.lateFall.lowerBound...Design.Opening.lateSpread
        // The day below may still be on its way down. Its row can be so low that both come closer.
        let next = index + 1
        let below = position(of: next, after: part).level - min(clear, middle(of: next) - goal)
        return Position(
            level: min(level, max(line, below)),
            loose: part.part(of: alone),
            sideways: spread(part, from: Design.Opening.lateSpread),
        )
    }

    private func spread(_ part: Double, from start: Double) -> Double {
        part.part(of: start...min(start + Design.Opening.spreading, 1)).eased
    }
}
