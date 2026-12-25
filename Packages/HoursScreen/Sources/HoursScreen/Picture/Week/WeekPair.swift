import HoursCore

/// The two weeks between which the strip stands, each as it stands at rest, with the events of the
/// work or of one calendar.
struct WeekPair {
    /// The week with the lower number, or nil as long as it has not been read.
    let last: WeekAtRest?
    /// The next one, or nil also at rest on a week, when nothing of it is seen.
    let next: WeekAtRest?
    /// The nearer one of them, which is under the cursor.
    let read: WeekTimes?
}

extension WeekPair {
    /// Creates the weeks at a place of the strip.
    ///
    /// - Parameters:
    ///   - calendar: The calendar that they are of, or nil for the work.
    ///   - strip: The strip below them.
    ///   - space: Where they stand, in a pose that says how far the strip has gone.
    ///   - clock: How each hour of the day is written.
    ///   - ruler: Tells the widths of the texts.
    init(
        of calendar: CalendarID?,
        above strip: StripPicture,
        in space: WeekSpace,
        _ clock: [String],
        _ ruler: Ruler,
    ) {
        let pose = space.pose
        let number = Int(pose.toldWeek.rounded(.down))
        let isBetween = pose.toldWeek > Double(number)
        let times = { (week: Int) in strip.times(of: week, for: calendar, in: pose) }
        let atRest = { (week: Int, times: WeekTimes?) in
            times.map { times in
                let steps = calendar == nil ? strip.steps(of: week, in: pose) : nil
                let known = steps ?? WeekSteps(at: times.column, most: strip.mostHours)
                return WeekAtRest(times, after: known, in: space, clock, ruler)
            }
        }
        let earlier = times(number)
        let later = isBetween ? times(number + 1) : nil
        last = atRest(number, earlier)
        next = atRest(number + 1, later)
        read = Int(pose.toldWeek.rounded()) == number ? earlier : later
    }
}
