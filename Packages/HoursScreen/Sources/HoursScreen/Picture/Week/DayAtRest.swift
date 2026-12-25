/// One day of a week at rest, with everything that has room in some space.
struct DayAtRest {
    /// An event, or several without a break.
    struct Event {
        let times: ClosedRange<Double>
        let hours: Double
        /// Its name, or nil when there is no room for it.
        let name: MeasuredText?
    }

    /// The actual hours.
    let hours: Double
    /// Whether the day is filled, which only counts when it has hours.
    let isOnSite: Bool
    /// Whether the day has a row in the opened week.
    let hasRow: Bool
    /// The letter of the weekday, or nil when its block has no room for it.
    let letter: MeasuredText?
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
