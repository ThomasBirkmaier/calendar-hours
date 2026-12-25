import HoursCore

/// A week as it stands at rest in some room: what has room there, and where.
///
/// All that depends on the widths of texts or on a least space is decided for each week by itself,
/// with nothing else open, and for each of its steps when a reading changes it. So nothing changes
/// its mind on the way, and nothing is half seen at rest.
struct WeekAtRest {
    /// The days from Monday to Sunday.
    let days: [DayAtRest]
    /// The dots of the days off in the line.
    let dots: DotsInLine
    /// The same as they stand once the hours have come to rest, or both with days on site and
    /// without them while the one gives way to the other.
    let dotsAtRest: [DotsInLine]
    /// The target hours, or nil when there are none worth a mark.
    let target: Double?
    /// For how much its line has room without days on site.
    let room: LineRoom
    /// How far this target has come with another reading, from 0 to 1.
    let targetSeen: Double
    /// How much is seen of the thin rest between the hours and the target, which at rest is a line
    /// when it is long enough and otherwise nothing.
    let restSeen: Double
    /// The scale of the times of day.
    let scale: TimeScale
    /// The hours of the day that are written above the scale, and how much is seen of all of it.
    let times: [WeekChange.Seen<WrittenHour>]
    let scaleSeen: Double
    /// Whether the calendars hold nothing for the week.
    let isEmpty: Bool

    /// Creates the week.
    ///
    /// - Parameters:
    ///   - week: The days and their events.
    ///   - steps: What was known of its hours and what is known now.
    ///   - space: Where it stands.
    ///   - clock: How each hour of the day is written.
    ///   - ruler: Tells the widths of the texts.
    init(
        _ week: WeekTimes,
        after steps: WeekSteps,
        in space: WeekSpace,
        _ clock: [String],
        _ ruler: Ruler,
    ) {
        let columns = space.columnsAtRest
        let columnsOfSteps = steps.all.map { space.columns(of: $0, among: steps) }
        let lines = zip(steps.all, columnsOfSteps).map(DayLine.init(of:in:))
        targetSeen = week.column.seenTarget * steps.seen(steps.all.map { $0.goal != nil })
        target = targetSeen > 0 ? week.column.target : nil
        let line = DayLine(of: week.column, to: target, in: columns, space.mostHours)
        let rows = space.rows { WeekRows(week, in: $0, clock, ruler) }
        let daysOff = DotsInLine(of: week, behind: line, in: columns)
        dots = daysOff
        dotsAtRest = steps.ends
            .map { DotsInLine(of: week, behind: lines[$0], in: columnsOfSteps[$0]) }
        days = week.days.indices.map { number in
            let day = week.days[number]
            let row = rows.days[number]
            return DayAtRest(
                entry: day.entry,
                hasRow: day.hasRow,
                letter: Self.letter(of: number, in: lines, after: steps, ruler),
                events: zip(day.blocks, row.names)
                    .map { DayAtRest.Event(times: $0.times, hours: $0.hours, names: $1) },
                commutes: day.commutes,
                dot: daysOff.hours[number].map { DayOffDot(behind: $0, row: row.dot) },
                notes: row.notes,
            )
        }
        room = week.column.room
        let needed = Design.DayLine.railComes.upperBound
        restSeen = targetSeen * steps.seen(lines.map { $0.target - $0.end >= needed })
        scale = TimeScale(hours: rows.hours, places: space.times)
        times = rows.times
        scaleSeen = rows.seen
        isEmpty = week.isEmpty
    }
}

extension WeekAtRest {
    /// Returns the letter of a day and how much of it is seen, or nil when its block in the line
    /// has too little room for it.
    private static func letter(
        of number: Int,
        in lines: [DayLine],
        after steps: WeekSteps,
        _ ruler: Ruler,
    ) -> WeekChange.Seen<MeasuredText>? {
        typealias Line = Design.DayLine
        let day = Weekday.allCases[number]
        let letter = ruler.measured(day.letter, Design.Text.letter)
        let sides = Line.gap + Line.letterSides.upperBound + Line.letterSides.upperBound
        let seen = steps.seen(
            zip(steps.all, lines)
                .map { step, line in
                    step.column.days[number].hours > 0
                        && letter.width <= line.days[number].length - sides
                }
        )
        return seen > 0 ? WeekChange.Seen(value: letter, part: seen) : nil
    }
}
