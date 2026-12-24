/// The names in the events of an opened week.
///
/// All of them are long or all are short, so that the same event has the same name on each day.
struct EventNames {
    /// The names by the days and their events, or nil where there is no room for one.
    let names: [[MeasuredText?]]

    /// Creates the names for the days of a week on its scale.
    init(_ days: [DayTimes], on scale: TimeScale, _ ruler: Ruler) {
        let isShort = days.lazy.flatMap(\.blocks)
            .contains { block in
                Self.name(block, isShort: false, on: scale, ruler) == nil
                    && Self.name(block, isShort: true, on: scale, ruler) != nil
            }
        names = days.map { day in
            let fitting = day.blocks.map { Self.name($0, isShort: isShort, on: scale, ruler) }
            let named = zip(day.blocks, fitting).filter { $1 != nil }.reduce(0) { $0 + $1.0.hours }
            // A name in one of many small events would look like a mistake.
            let isWorthIt = named * Design.DayTime.hoursOfTitle >= day.entry.hours
            return isWorthIt ? fitting : fitting.map { _ in nil }
        }
    }

    private static func name(
        _ block: EventBlock,
        isShort: Bool,
        on scale: TimeScale,
        _ ruler: Ruler,
    ) -> MeasuredText? {
        let side = Design.DayTime.titleSides.upperBound
        return ruler.first(
            of: [isShort ? block.names.last : block.names.first].compactMap(\.self),
            Design.Text.title,
            in: scale.places(of: block.times).length - side - side,
        )
    }
}
