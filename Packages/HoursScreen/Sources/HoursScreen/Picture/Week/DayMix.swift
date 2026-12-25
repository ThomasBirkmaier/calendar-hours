import HoursCore

/// One day of the week while the strip goes from one week to the next one.
struct DayMix {
    /// An event that both weeks have, or that comes or goes.
    struct Event {
        /// The hours that it takes in the line, which grow out of nothing or shrink to nothing.
        let hours: Double
        /// Its times.
        ///
        /// One that comes or goes keeps its own, but for what another one covers that goes from the
        /// one week to the other.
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
    let filled: Double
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
    init(_ last: DayAtRest?, _ next: DayAtRest?, _ weekday: Weekday, _ change: WeekChange) {
        hours = (last?.entry.hours ?? 0).mixed(with: next?.entry.hours ?? 0, change.part)
        // A day without hours is neither filled nor outlined, so it has no say in this.
        let (look, nextLook) = (last?.entry.look, next?.entry.look)
        let fills = [look, nextLook].map { $0.flatMap { $0.inColumn > 0 ? $0.filled : nil } }
        presence = (look?.inColumn ?? 0).mixed(with: nextLook?.inColumn ?? 0, change.part)
        let fill = fills[0] ?? fills[1] ?? 0
        filled = fill.mixed(with: fills[1] ?? fill, change.part)
        // Without a week the rows stay where they are.
        row = change.presence(
            last?.hasRow ?? weekday.isWorkingDay,
            next?.hasRow ?? weekday.isWorkingDay,
        )
        rowSeen = change.seen(last?.hasRow, next?.hasRow) { $0 && $1 ? true : nil }
            .reduce(0) { $1.value ? max($0, $1.part) : $0 }
        letters = Self.letters(last?.letter, next?.letter, change)
        events = Self.events(last?.events ?? [], next?.events ?? [], change)
        commutes = Self.commutes(last?.commutes ?? [], next?.commutes ?? [], change)
        dots = change.seen(last?.dot, next?.dot) { $0.mixed(with: $1, change.part) }
        notes = change.seen(last?.note, next?.note) { $0.mixed(with: $1, change.part) }
    }

    /// Returns the letters, each of which may itself come or go with another reading.
    private static func letters(
        _ last: WeekChange.Seen<MeasuredText>?,
        _ next: WeekChange.Seen<MeasuredText>?,
        _ change: WeekChange,
    ) -> [WeekChange.Seen<MeasuredText>] {
        change.seen(last, next) { last, next in
            guard last.value == next.value else { return nil }
            return WeekChange.Seen(
                value: last.value,
                part: last.part.mixed(with: next.part, change.part),
            )
        }
        .map { WeekChange.Seen(value: $0.value.value, part: $0.part * $0.value.part) }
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
