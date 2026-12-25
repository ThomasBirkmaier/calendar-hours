/// A week as it stands at rest in some room: what has room there, and where.
///
/// All that depends on the widths of texts or on a least space is decided for each week by itself,
/// with nothing else open. So nothing changes its mind on the way, and nothing is half seen at
/// rest.
struct WeekAtRest {
    private typealias Scale = Design.DayScale

    /// The days from Monday to Sunday.
    let days: [DayAtRest]
    /// Where the dots of the days off stand in the line, or nil for a day that is not off.
    let dots: [Double?]
    /// The target hours, or nil when there are none worth a mark.
    let target: Double?
    /// The hours for which its line has room without days on site, or nil without a weekly target,
    /// when it keeps the scale of the strip.
    let whole: Double?
    /// How far this target has come with another reading, from 0 to 1.
    let targetSeen: Double
    /// How much is seen of the thin rest between the hours and the target, which at rest is a line
    /// when it is long enough and otherwise nothing.
    let restSeen: Double
    /// The scale of the times of day.
    let scale: TimeScale
    /// The hours of the day that are written above the scale, or nothing without an event.
    let times: [WrittenHour]
    /// Whether any day holds an event, and whether the calendars hold nothing for the week.
    let hasEvents: Bool
    let isEmpty: Bool

    /// Creates the week.
    ///
    /// - Parameters:
    ///   - week: The days and their events.
    ///   - space: Where it stands.
    ///   - most: The hours of the longest week on the strip.
    ///   - clock: How each hour of the day is written.
    ///   - ruler: Tells the widths of the texts.
    init(
        _ week: WeekTimes,
        in space: WeekSpace,
        most: Double,
        _ clock: [String],
        _ ruler: Ruler,
    ) {
        let (room, columns) = (space.room, space.columnsAtRest)
        let goal = week.column.target.flatMap { $0 > Design.DayLine.leastTarget ? $0 : nil }
        let line = Self.line(of: week, to: goal ?? 0, in: columns, most)
        let measure = TimeScale(hours: week.hours, places: room.times)
        let names = EventNames(week.days, on: measure, ruler).names
        let behind = Self.dots(of: week, behind: line, in: columns)
        days = week.days.indices.map { number in
            let day = week.days[number]
            let place = DayOffPlace(
                day.dayOff.isEmpty && !week.isEmpty ? day.noEvents : day.dayOff,
                beside: day.times.map(measure.places),
                in: room.times,
                until: columns.right - Self.dash(ruler),
                ruler,
            )
            return DayAtRest(
                entry: day.entry,
                hasRow: day.hasRow,
                letter: Self.letter(of: day, in: line.days[number], week.settles, ruler),
                events: zip(day.blocks, names[number])
                    .map { DayAtRest.Event(times: $0.times, hours: $0.hours, name: $1) },
                commutes: week.commutes[number].map { $0.clamped(to: week.hours) },
                dot: behind[number].map { DayOffDot(behind: $0, row: place.dot) },
                note: place.note,
            )
        }
        dots = behind.map { $0.map(line.place) }
        target = goal
        whole = week.whole
        targetSeen = goal == nil ? 0 : week.column.seenTarget
        let hasRest = line.target - line.end >= Design.DayLine.railComes.upperBound
        restSeen = (hasRest ? 1 : 0).mixed(with: targetSeen, week.settles)
        scale = measure
        hasEvents = week.hasEvents
        isEmpty = week.isEmpty
        times = hasEvents ? Self.times(on: measure, clock, ruler) : []
    }
}

extension WeekAtRest {
    /// Returns the line of the days and of their target.
    private static func line(
        of week: WeekTimes,
        to goal: Double,
        in columns: Columns,
        _ most: Double,
    ) -> DayLine {
        DayLine(
            week.days.map { ($0.entry.hours, $0.entry.look.inColumn) },
            target: goal,
            in: columns,
            most: most,
            whole: week.whole ?? most + Design.Strip.spareHours,
        )
    }

    /// Returns how many hours the dot of each day off stands behind everything else.
    ///
    /// They stand as far from each other as if work was done on them, or closer where a long week
    /// leaves less room.
    private static func dots(
        of week: WeekTimes,
        behind line: DayLine,
        in columns: Columns,
    ) -> [Double?] {
        let count = Double(week.days.count { !$0.dayOff.isEmpty })
        let room = line.room(until: columns.hours - Design.DayLine.dotsFoot)
        let step = min(week.workingDay, room / max(count - 1.0.half, 1.0.half))
        var place = -step.half
        return week.days.map { day in
            guard !day.dayOff.isEmpty else { return nil }
            place += step
            return place
        }
    }

    /// Returns the letter of a day, or nil when its block in the line has too little room for it.
    private static func letter(
        of day: DayTimes,
        in place: ClosedRange<Double>,
        _ settles: Double,
        _ ruler: Ruler,
    ) -> MeasuredText? {
        typealias Line = Design.DayLine
        guard day.entry.hours > 0 else { return nil }
        // On its way to another length it comes or goes evenly with the space beside the letter.
        let side = settles > 0 ? Line.letterSides.lowerBound : Line.letterSides.upperBound
        let sides = Line.gap + side + side
        return ruler.first(
            of: [day.entry.weekday.letter],
            Design.Text.letter,
            in: place.length - sides,
        )
    }

    /// Returns the room at the end of a row for what stands there for no hours.
    private static func dash(_ ruler: Ruler) -> Double {
        ruler.measured(Wording.noFigure, Design.Text.hours).width + Design.DayTime.dotAir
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
