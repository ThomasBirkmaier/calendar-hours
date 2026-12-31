import HoursCore

/// What the rows of the days have in common: the room for each of them, and the times of day above
/// them.
struct RowFrame {
    /// The room for a day.
    struct Row: Hashable {
        /// How much of a row the day has, from 0 to 1.
        let height: Double
        /// How much is seen of the lines and texts of its row.
        let seen: Double
    }

    /// The days from Monday to Sunday.
    let rows: [Row]
    /// From when to when the times of day go.
    let hours: ClosedRange<Double>
    /// The hours that are written above them.
    let times: [WeekChange.Seen<WrittenHour>]
    /// How much is seen of all times of day, which an opened week without an event does not have.
    let seen: Double
    /// How much is there of the line at the time that it is.
    ///
    /// Only the week of today has it, as long as its times of day hold this time and today has a
    /// row.
    let now: Double

    /// The frame of a week that has not been read, beside which this one comes or goes: the rows
    /// stay where they are, and nothing of them is seen.
    var unread: Self {
        let days = Weekday.allCases.map { Row(height: $0.isWorkingDay ? 1 : 0, seen: 0) }
        return Self(rows: days, hours: hours, times: [], seen: 0, now: 0)
    }

    /// Returns the frame on the way to another one, which goes evenly from the scale of one to that
    /// of the other.
    func mixed(with next: Self, _ change: WeekChange) -> Self {
        Self(
            rows: zip(rows, next.rows)
                .map { last, row in
                    Row(
                        height: last.height.mixed(with: row.height, change.part),
                        seen: change.seen(last.seen, row.seen),
                    )
                },
            hours: hours.mixed(with: next.hours, change.part),
            times: change.seen(times, next.times),
            seen: change.seen(seen, next.seen),
            now: change.seen(now, next.now),
        )
    }
}

extension RowFrame {
    /// Creates the frame that the weeks of several calendars share while one of them takes the rows
    /// from another, or nil when none of them is known.
    ///
    /// - Parameter frames: The frame of each at rest, and how much of the rows it has taken, which
    ///   only the first one can have lost whole.
    init?(shared frames: [(frame: Self, part: Double)]) {
        guard let first = frames.first else { return nil }
        self =
            frames.dropFirst()
            .reduce(first) { last, next in
                let whole = last.part + next.part
                let change = WeekChange(toCalendar: next.part / whole)
                return (last.frame.mixed(with: next.frame, change), whole)
            }
            .frame
    }
}
