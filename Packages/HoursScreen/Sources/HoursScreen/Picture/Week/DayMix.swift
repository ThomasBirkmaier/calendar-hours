/// One day of the week while the strip goes from one week to the next one.
struct DayMix {
    /// An event that both weeks have, or that comes or goes.
    struct Event {
        /// The hours that it takes in the line, which grow out of nothing or shrink to nothing.
        let hours: Double
        /// Its times, which one that comes or goes keeps.
        let times: ClosedRange<Double>
        /// How far both weeks have it, from 0 when the week that is seen does not to 1.
        let presence: Double
        /// How much of it is seen in the row, from 0 to 1.
        let seen: Double
        let names: [WeekChange.Seen<MeasuredText>]
    }

    /// The hours of the day in the line.
    let hours: Double
    /// How far it has hours, from 0 to 1, whatever their number is.
    let presence: Double
    /// How far it is filled, from 0 for a day at home to 1 for one on site.
    let onSite: Double
    /// How much of a row the day has, from 0 to 1.
    let row: Double
    /// How much is seen of the lines and texts of its row.
    let rowSeen: Double
    let letters: [WeekChange.Seen<MeasuredText>]
    let events: [Event]
    let commutes: [WeekChange.Seen<ClosedRange<Double>>]
    let dots: [WeekChange.Seen<DayOffDot>]
    let notes: [WeekChange.Seen<DayNote>]

    /// Creates the day from the same weekday of both weeks, each of them nil when its week has not
    /// been read.
    init(_ last: DayAtRest?, _ next: DayAtRest?, _ weekday: Int, _ change: WeekChange) {
        hours = (last?.hours ?? 0).mixed(with: next?.hours ?? 0, change.part)
        // A day without hours is neither filled nor outlined, so it has no say in this.
        let fills = [last, next].map { $0.flatMap { $0.hours > 0 ? $0.isOnSite ? 1.0 : 0 : nil } }
        presence = (fills[0] == nil ? 0 : 1.0).mixed(with: fills[1] == nil ? 0 : 1, change.part)
        let fill = fills[0] ?? fills[1] ?? 0
        onSite = fill.mixed(with: fills[1] ?? fill, change.part)
        // Without a week the rows stay where they are.
        let rows = [last, next].map { $0?.hasRow ?? (weekday < Design.Open.workingDays) }
        row = (rows[0] ? 1.0 : 0).mixed(with: rows[1] ? 1 : 0, change.part)
        rowSeen = change.seen(last?.hasRow, next?.hasRow) { $0 && $1 ? true : nil }
            .reduce(0) { $1.value ? max($0, $1.part) : $0 }
        letters = change.seen(last?.letter, next?.letter)
        events = Self.events(last?.events ?? [], next?.events ?? [], change)
        commutes = Self.commutes(last?.commutes ?? [], next?.commutes ?? [], change)
        dots = change.seen(last?.dot, next?.dot) { $0.mixed(with: $1, change.part) }
        notes = change.seen(last?.note, next?.note) { $0.mixed(with: $1, change.part) }
    }

    private static func events(
        _ last: [DayAtRest.Event],
        _ next: [DayAtRest.Event],
        _ change: WeekChange,
    ) -> [Event] {
        EventPair.pairs(last, next, by: \.times)
            .map { pair in
                switch pair {
                case .both(let both):
                    Event(
                        hours: both.last.hours.mixed(with: both.next.hours, change.part),
                        times: both.last.times.mixed(with: both.next.times, change.part),
                        presence: 1,
                        seen: 1,
                        names: change.seen(both.last.name, both.next.name),
                    )
                case .last(let event): Self.event(event, 1 - change.part, seen: change.last)
                case .next(let event): Self.event(event, change.part, seen: change.next)
                }
            }
            // Just before the next week, nothing at all may be left of one.
            .filter { $0.presence > 0 }
    }

    /// Returns an event that only one of the weeks has, whose name comes and goes with it.
    private static func event(_ event: DayAtRest.Event, _ part: Double, seen: Double) -> Event {
        Event(
            hours: event.hours * part,
            times: event.times,
            presence: part,
            seen: seen,
            names: [event.name].compactMap(\.self).map { WeekChange.Seen(value: $0, part: 1) },
        )
    }

    private static func commutes(
        _ last: [ClosedRange<Double>],
        _ next: [ClosedRange<Double>],
        _ change: WeekChange,
    ) -> [WeekChange.Seen<ClosedRange<Double>>] {
        EventPair.pairs(last, next, by: \.self)
            .map { pair in
                switch pair {
                case .both(let both):
                    WeekChange.Seen(value: both.last.mixed(with: both.next, change.part), part: 1)
                case .last(let times): WeekChange.Seen(value: times, part: change.last)
                case .next(let times): WeekChange.Seen(value: times, part: change.next)
                }
            }
    }
}
