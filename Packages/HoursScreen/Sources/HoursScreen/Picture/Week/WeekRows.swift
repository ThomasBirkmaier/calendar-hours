import HoursCore

/// What has room in the rows of a week: the hours above them, the names of the events and what
/// stands beside these, each with how much of it is seen.
///
/// At rest in an arrangement that is all or nothing.
struct WeekRows {
    /// The days from Monday to Sunday.
    let days: [WeekRow]
    let frame: RowFrame

    /// Returns the rows on the way to those of the next arrangement, with the reasons for days off
    /// on a way of their own.
    func mixed(with next: Self, _ change: WeekChange, _ daysOff: WeekChange) -> Self {
        Self(
            days: zip(days, next.days).map { $0.mixed(with: $1, change, daysOff) },
            frame: frame.mixed(with: next.frame, change),
        )
    }
}

extension WeekRows {
    private typealias Scale = Design.DayScale

    /// Creates the rows of a week at rest.
    ///
    /// - Parameters:
    ///   - week: The days and their events.
    ///   - space: The room of an arrangement.
    ///   - clock: Tells the time and how each hour is written.
    ///   - ruler: Tells the widths of the texts.
    init(_ week: WeekTimes, in space: RowSpace, _ clock: WallClock, _ ruler: Ruler) {
        let scale = TimeScale(hours: week.hours(besides: space.usual), places: space.times)
        let names =
            space.isWide
            ? EventNames(standing: week.days, on: scale, ruler)
            : EventNames(week.days, on: scale, ruler)
        // Where the days always stand, so does the scale. An opened week without an event has none.
        let hasTimes = space.isWide || week.hasEvents
        let hasRow = { (day: Day) in week.days.contains { $0.day == day && $0.hasRow } }
        days = zip(week.days, names.names)
            .map { day, names in
                let hasWords = day.dayOff.isEmpty && !week.isEmpty
                return WeekRow(
                    hasWords ? day.noEvents : day.dayOff,
                    day,
                    names,
                    on: scale,
                    in: space,
                    ruler,
                )
            }
        frame = RowFrame(
            rows: week.days.map { day in
                RowFrame.Row(height: day.hasRow ? 1 : 0, seen: day.hasRow ? 1 : 0)
            },
            hours: scale.hours,
            times: hasTimes ? WeekChange.Seen.all(Self.times(on: scale, clock.hours, ruler)) : [],
            seen: hasTimes ? 1 : 0,
            now: hasTimes && hasRow(clock.day) && scale.hours.contains(clock.hour) ? 1 : 0,
        )
    }

    /// Returns the hours that are written above the scale: as many as leave space between them.
    private static func times(
        on scale: TimeScale,
        _ clock: [String],
        _ ruler: Ruler,
    ) -> [WrittenHour] {
        for step in [Scale.step, Scale.wideStep, Scale.widestStep] {
            let hours = stride(from: 0, to: clock.count, by: step)
                .map { hour in
                    let text = ruler.measured(clock[hour], Design.Text.time)
                    return WrittenHour(hour: Double(hour), text: text)
                }
                .filter { scale.hours.contains($0.hour) }
            let widest = hours.map(\.text.width).reduce(0, max)
            if widest + Scale.air <= Double(step) * scale.hour { return hours }
        }
        return []
    }
}
