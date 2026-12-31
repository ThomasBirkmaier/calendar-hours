import HoursCore

/// The days of a week at one moment, each where it is on its way between the line and its row.
struct WeekScene {
    private let week: WeekMix
    private let space: WeekSpace
    private let opening: WeekOpening
    private let line: DayLine
    /// The scale of the times of day.
    private let scale: TimeScale
    /// The days from Monday to Sunday.
    private let days: [DayPicture]
    /// The event that is read, or nil.
    private let read: HoursPicture.Read?

    /// Creates the days of a week in a space, in which an event may be read.
    init(_ week: WeekMix, reading event: ReadEvent?, in space: WeekSpace) {
        let way = space.ways(of: week.frame.rows.map(\.height))
        self.week = week
        self.space = space
        opening = way
        let places = DayLine(
            week.days.map { ($0.hours, $0.presence) },
            target: week.target,
            in: space.columns,
            most: space.mostHours,
            room: week.room,
        )
        line = places
        let times = TimeScale(hours: week.frame.hours, places: space.times)
        scale = times
        let pictures = week.days.enumerated()
            .map { index, day in
                DayPicture(
                    day,
                    index,
                    in: places,
                    way.position(of: index, after: space.opening),
                    DayPicture.Row(
                        height: way.height(of: index),
                        block: way.block(of: index),
                        seen: week.frame.rows[index].seen,
                    ),
                    times,
                    space,
                )
            }
        days = pictures
        read = event.map { ($0, pictures[$0.day].top(of: $0)) }
    }

    /// Draws the week.
    ///
    /// - Parameters:
    ///   - today: The weekday of today.
    ///   - distance: How far the present week is away, in weeks.
    ///   - clock: Tells the time that it is.
    ///   - light: The light in which it is seen.
    /// - Returns: The marks, what lies behind first.
    func marks(
        today: Weekday,
        _ distance: Double,
        _ clock: WallClock,
        _ light: Light,
    ) -> [Mark] {
        let seen = space.seen * space.days
        guard seen > 0 else { return [] }
        let hours = HoursPicture(
            frame: week.frame,
            calendar: week.calendar,
            scale: scale,
            space: space,
            days: opening.top...opening.bottom,
            read: read,
        )
        let picture = DayLinePicture(week: week, line: line, space: space)
        let present = picture.today(below: days[today.rawValue].whole, distance)
        let time = days[clock.day.weekday.rawValue].line(at: clock.hour, week.frame.now * seen)
        let marks =
            hours.marks().lit(by: light, as: .scale) + days.dropFirst().map(\.hairline)
            + picture.marks().lit(by: light, as: .target)
            + days.flatMap { $0.ground(in: light) }
            + days.flatMap(\.front).lit(by: light, as: .home)
        // What only takes something away does so to the end. If it faded with what it covers, the
        // inside of a day at home would be grey on the way.
        return marks.map { $0.tone == .open ? $0 : $0.faded(to: seen) }
            + [present].compactMap(\.self) + time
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
