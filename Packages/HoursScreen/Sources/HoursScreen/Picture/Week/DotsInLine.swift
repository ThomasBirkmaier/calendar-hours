/// The dots of the days off behind the hours of a week in its line.
struct DotsInLine {
    /// How many hours each stands behind everything else, or nil for a day that is not off.
    let hours: [Double?]
    /// Where each of them stands.
    let places: [Double?]
    /// The room for the reasons below them.
    let room: ClosedRange<Double>

    /// Creates the dots.
    ///
    /// They stand as far from each other as if work was done on them, or closer where a long week
    /// leaves less room.
    init(of week: WeekTimes, behind line: DayLine, in columns: Columns) {
        let count = Double(week.days.count { !$0.dayOff.isEmpty })
        let free = line.room(until: columns.hours - Design.DayLine.dotsFoot)
        let step = min(week.workingDay, free / max(count - 1.0.half, 1.0.half))
        var place = -step.half
        hours = week.days.map { day in
            guard !day.dayOff.isEmpty else { return nil }
            place += step
            return place
        }
        places = hours.map { $0.map(line.place) }
        room = columns.left...columns.hours
    }
}
