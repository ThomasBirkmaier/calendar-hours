/// One day of a week at rest, with everything that has room there.
struct DayAtRest {
    /// An event, or several without a break.
    struct Event {
        let times: ClosedRange<Double>
        let hours: Double
        /// Its name, or nothing when there is no room for it, and two of them on the way from one
        /// arrangement to the next.
        let names: [WeekChange.Seen<EventName>]
    }

    /// The actual hours and what the day is, which can be on their way to those of another reading.
    let entry: WeekColumn.Entry
    /// The letter of the weekday and how much of it is seen, or nil when its block has no room for
    /// it.
    let letter: WeekChange.Seen<MeasuredText>?
    /// The work, from morning to evening.
    let events: [Event]
    /// The ways to work and back.
    let commutes: [ClosedRange<Double>]
    /// The dot of a day off, or two of them on the way from one arrangement to the next, and none
    /// when it is not off.
    let dots: [WeekChange.Seen<DayOffDot>]
    /// Why the day is off or that it holds no event, or nothing when there is nothing to say or no
    /// room for it.
    let notes: [WeekChange.Seen<DayNote>]
}
