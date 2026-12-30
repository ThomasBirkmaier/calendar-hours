extension ReadEvent {
    /// Creates the event that is read on the way of the strip, of the calendar and of the
    /// arrangement, or nil when nothing of it is seen.
    ///
    /// It comes and goes with its week and with its calendar, and is away while the rows go to
    /// another arrangement.
    ///
    /// - Parameters:
    ///   - reading: The event, and how much of it is seen when everything rests.
    ///   - pair: The weeks between which the strip stands.
    ///   - change: The way of the strip from the one to the other.
    ///   - space: Where they stand.
    ///   - formats: How the device writes times.
    ///   - clock: Tells the time and how each hour is written.
    ///   - ruler: Tells the widths of the texts.
    init?(
        _ reading: EventReading,
        in pair: WeekPair,
        _ change: WeekChange,
        _ space: WeekSpace,
        _ formats: Formats,
        _ clock: WallClock,
        _ ruler: Ruler,
    ) {
        let seen = reading.seen * pair.source.seen * space.notes
        let events = zip(pair.times, [change.last, change.next])
            .compactMap { times, part -> Self? in
                guard let times, seen * part > 0 else { return nil }
                let now = EventReading(reading.event, seen: seen * part)
                return Self(now, in: times, space.restOfRows, formats, clock, ruler)
            }
        guard let event = events.first else { return nil }
        self = event
    }
}
