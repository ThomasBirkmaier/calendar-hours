/// The way of the days from the line of the week into rows of their own.
///
/// The days come loose one after the other, the last one first, like the slats of a blind. A day
/// first drops clear of the line and then goes sideways, so two days never share a place.
///
/// It places whole days only. The marks of the events, their titles and the hours above them are
/// still missing.
public struct WeekOpening: Hashable, Sendable {
    /// Where a day is on its way.
    public struct Position: Hashable, Sendable {
        /// The height of its middle.
        public let level: Double
        /// How far it has gone from its place in the line to its times of day, from 0 to 1.
        public let sideways: Double
    }

    /// The middle of the line.
    let line: Double
    /// The upper edge of the first row.
    let top: Double
    /// The height of a row.
    let row: Double
    /// The number of days that have a row.
    let count: Int
    /// The height of a block.
    public let block: Double

    /// How far the middles of two days are apart when they are clear of each other.
    private var clear: Double { block + Design.Opening.gap }

    /// Returns the middle of the row of a day.
    func middle(of index: Int) -> Double {
        top + Double(index) * row + row.half
    }

    /// Returns where a day is after a part of the way.
    public func position(of index: Int, after part: Double) -> Position {
        middle(of: index) - line > clear ? slat(index, part) : lateDay(index, part)
    }

    /// Returns where a day is that comes loose when the days after it are far enough down.
    private func slat(_ index: Int, _ part: Double) -> Position {
        let last = middle(of: count - 1)
        // The rows below this one are on their way first.
        let below = last - middle(of: index)
        let lowest = line.mixed(with: last, part.part(of: 0...Design.Opening.falling))
        let loose = Design.Opening.falling * (below + clear) / (last - line)
        return Position(level: max(line, lowest - below), sideways: spread(part, from: loose))
    }

    /// Returns where a day is whose row lies so close to the line that it is never clear of it.
    ///
    /// It spreads last, when no other day is left in the line.
    private func lateDay(_ index: Int, _ part: Double) -> Position {
        let end = middle(of: index)
        let level = line.mixed(with: end, part.part(of: Design.Opening.lateFall).eased)
        // The day below may still be on its way down.
        let below = index + 1 < count ? position(of: index + 1, after: part).level - clear : end
        return Position(
            level: min(level, max(line, below)),
            sideways: spread(part, from: Design.Opening.lateSpread),
        )
    }

    private func spread(_ part: Double, from start: Double) -> Double {
        part.part(of: start...min(start + Design.Opening.spreading, 1)).eased
    }
}
