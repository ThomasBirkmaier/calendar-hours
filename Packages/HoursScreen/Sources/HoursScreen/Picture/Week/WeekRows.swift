import HoursCore

/// What has room in the rows of a week: the hours above them, the names of the events and what
/// stands beside these, each with how much of it is seen.
///
/// At rest in an arrangement that is all or nothing.
struct WeekRows {
    /// The days from Monday to Sunday.
    let days: [WeekRow]
    /// From when to when the times of day go.
    let hours: ClosedRange<Double>
    /// The hours that are written above them.
    let times: [WeekChange.Seen<WrittenHour>]
    /// How much is seen of all times of day.
    let seen: Double

    /// Returns the rows on the way to those of the next arrangement.
    func mixed(with next: Self, _ change: WeekChange) -> Self {
        Self(
            days: zip(days, next.days).map { $0.mixed(with: $1, change) },
            hours: hours.mixed(with: next.hours, change.part),
            times: change.seen(times, next.times),
            seen: change.seen(seen, next.seen),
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
    ///   - clock: How each hour of the day is written.
    ///   - ruler: Tells the widths of the texts.
    init(_ week: WeekTimes, in space: RowSpace, _ clock: [String], _ ruler: Ruler) {
        let scale = TimeScale(hours: week.hours(besides: space.usual), places: space.times)
        let names =
            space.isWide
            ? EventNames(standing: week.days, on: scale, ruler)
            : EventNames(week.days, on: scale, ruler)
        // Where the days always stand, so does the scale. An opened week without an event has none.
        let hasTimes = space.isWide || week.hasEvents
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
        hours = scale.hours
        times = hasTimes ? WeekChange.Seen.all(Self.times(on: scale, clock, ruler)) : []
        seen = hasTimes ? 1 : 0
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
