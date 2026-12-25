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
        let fitting = days.map { day in
            day.blocks.map { Self.name($0, isShort: isShort, on: scale, ruler) }
        }
        let named = zip(days, fitting).map(Self.hours)
        // A name in one of many small events would look like a mistake, and so would one in a week
        // whose other events have none.
        let all = days.reduce(0) { $0 + $1.entry.hours }
        let isWorthIt = named.reduce(0, +) * Design.DayTime.titlesOfWeek >= all
        names = days.indices.map { number in
            let isWorthItHere =
                named[number] * Design.DayTime.titlesOfDay >= days[number].entry.hours
            return isWorthIt && isWorthItHere ? fitting[number] : fitting[number].map { _ in nil }
        }
    }

    /// Returns how many hours of a day the events with a name have.
    private static func hours(of day: DayTimes, named names: [MeasuredText?]) -> Double {
        zip(day.blocks, names).filter { $1 != nil }.reduce(0) { $0 + $1.0.hours }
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
