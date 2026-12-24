import HoursCore

/// The days of a week at one moment, each where it is on its way between the line and its row.
struct WeekScene {
    private let week: WeekMix
    private let space: WeekSpace
    private let opening: WeekOpening
    /// The days from Monday to Sunday.
    private let days: [DayPicture]

    /// Creates the days of a week in a space.
    init(_ week: WeekMix, in space: WeekSpace) {
        let way = space.room.opening(week.days.map(\.row))
        self.week = week
        self.space = space
        opening = way
        var start = space.columns.left
        days = week.days.enumerated()
            .map { index, day in
                let place = start...(start + day.hours * space.hour)
                start = place.upperBound
                return DayPicture(
                    day,
                    in: place,
                    way.position(of: index, after: space.opening),
                    row: way.height(of: index),
                    block: way.block(of: index),
                    week.scale,
                    space,
                )
            }
    }

    /// Draws the week.
    ///
    /// - Parameters:
    ///   - clock: How each hour of the day is written.
    ///   - today: The weekday of today.
    ///   - distance: How far the present week is away, in weeks.
    /// - Returns: The marks, what lies behind first.
    func marks(_ clock: [String], today: Weekday, _ distance: Double) -> [Mark] {
        let hours = HoursPicture(
            week: week,
            space: space,
            clock: clock,
            days: opening.top...opening.bottom,
        )
        let line = DayLinePicture(week: week, space: space)
        let present = line.today(below: days[today.rawValue].whole, distance)
        let marks =
            hours.marks() + days.dropFirst().map(\.hairline) + line.marks()
            + days.flatMap(\.ground) + days.flatMap(\.front)
        return marks.map { $0.faded(to: space.seen) } + [present].compactMap(\.self)
    }

    /// Places the texts of the days.
    ///
    /// - Parameters:
    ///   - times: The week under the cursor.
    ///   - today: The day of today.
    /// - Returns: The rows, or nothing as long as the week is a line.
    func rows(_ times: WeekTimes, today: Day) -> [DayPlace] {
        guard space.opening > 0 else { return [] }
        return zip(times.days, days)
            .filter(\.0.hasRow)
            .map { DayPlace($0, isToday: $0.day == today, $1) }
    }
}
