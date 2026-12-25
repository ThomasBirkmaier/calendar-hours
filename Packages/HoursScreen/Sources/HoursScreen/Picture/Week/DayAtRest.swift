/// One day of a week at rest, with everything that has room in some space.
struct DayAtRest {
    /// An event, or several without a break.
    struct Event {
        let times: ClosedRange<Double>
        let hours: Double
        /// Its name, or nil when there is no room for it.
        let name: MeasuredText?
    }

    /// The actual hours and what the day is, which can be on their way to those of another reading.
    let entry: WeekColumn.Entry
    /// Whether the day has a row in the opened week.
    let hasRow: Bool
    /// The letter of the weekday and how much of it is seen, or nil when its block has no room for
    /// it.
    let letter: WeekChange.Seen<MeasuredText>?
    /// The work, from morning to evening.
    let events: [Event]
    /// The ways to work and back.
    let commutes: [ClosedRange<Double>]
    /// The dot of a day off, or nil when it is not off.
    let dot: DayOffDot?
    /// Why the day is off or that it holds no event, or nil when there is nothing to say or no
    /// room for it.
    let note: DayNote?
}
