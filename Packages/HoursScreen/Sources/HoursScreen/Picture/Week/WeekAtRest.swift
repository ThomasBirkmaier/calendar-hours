/// A week as it stands at rest in some space: what has room there, and where.
///
/// All that depends on the widths of texts is decided for each week by itself. So nothing changes
/// its mind while the strip goes from one week to another.
struct WeekAtRest {
    private typealias Scale = Design.DayScale

    /// The days from Monday to Sunday.
    let days: [DayAtRest]
    /// The target hours, or nil when there are none worth a mark.
    let target: Double?
    /// The scale of the times of day.
    let scale: TimeScale
    /// The hours of the day that are written above the scale, or nothing without an event.
    let times: [WrittenHour]
    /// Whether any day holds an event, and whether none does and none is off.
    let hasEvents: Bool
    let isEmpty: Bool

    /// Creates the week.
    ///
    /// - Parameters:
    ///   - week: The days and their events.
    ///   - space: Where it stands.
    ///   - clock: How each hour of the day is written.
    ///   - ruler: Tells the widths of the texts.
    init(_ week: WeekTimes, in space: WeekSpace, _ clock: [String], _ ruler: Ruler) {
        let measure = TimeScale(hours: week.hours, places: space.times)
        let names = EventNames(week.days, on: measure, ruler).names
        var dots = Self.dots(of: week, in: space).makeIterator()
        days = zip(week.days, names)
            .map { day, names in
                let isOff = !day.dayOff.isEmpty
                let place = DayOffPlace(
                    isOff ? day.dayOff : week.isEmpty ? [] : [day.noEvents].compactMap(\.self),
                    beside: day.times.map(measure.places),
                    in: space.times,
                    ruler,
                )
                return DayAtRest(
                    hours: day.entry.hours,
                    isOnSite: day.entry.isOnSite,
                    hasRow: day.hasRow,
                    letter: day.entry.hours > 0
                        ? ruler.measured(day.entry.weekday.letter, Design.Text.letter) : nil,
                    events: zip(day.blocks, names)
                        .map { DayAtRest.Event(times: $0.times, hours: $0.hours, name: $1) },
                    commutes: day.commutes,
                    dot: isOff ? dots.next().map(place.dot) : nil,
                    note: place.note,
                )
            }
        target = week.column.target.flatMap { $0 > Design.DayLine.leastTarget ? $0 : nil }
        scale = measure
        hasEvents = week.hasEvents
        isEmpty = week.isEmpty
        times = hasEvents ? Self.times(on: measure, clock, ruler) : []
    }

    /// Returns the places of the dots for the days off behind the hours or the target.
    ///
    /// They stand as far from each other as if work was done on them, or closer where a long week
    /// leaves less room.
    private static func dots(of week: WeekTimes, in space: WeekSpace) -> [Double] {
        let count = week.days.count { !$0.dayOff.isEmpty }
        guard count > 0 else { return [] }
        let hours = max(week.column.hours, week.column.target ?? 0)
        let start = space.columns.left + hours * space.hour
        let room = max(space.columns.hours - Design.DayLine.dotsFoot - start, 0)
        let step = min(Design.DayLine.day * space.hour, room / (Double(count) - 1.0.half))
        return (0..<count).map { start + (Double($0) + 1.0.half) * step }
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
