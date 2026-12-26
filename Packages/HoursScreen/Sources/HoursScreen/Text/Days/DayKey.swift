public import HoursCore

/// What the signs on the strip mean while days on site are open, and how many days of each kind a
/// period has.
///
/// It has the place of the other calendars where the days of the week always stand. A narrower
/// screen has no such place, and says the same in one line as a `RateSplit`.
public struct DayKey: Hashable, Sendable {
    /// The days of one kind, which have a sign of their own: a full block for a day on site, an
    /// outline for one at home, and a dot for a day off.
    public struct Entry: Hashable, Sendable, Identifiable {
        /// What the days are for the attendance rate.
        public let id: DayRecord.Attendance
        /// The name of the kind, such as “On site”.
        public let name: String
        /// How many there are, such as “3”, or “0” for none.
        public let count: Slot<String>
    }

    /// The name of the period whose days these are.
    public let name: PeriodName
    /// The kinds, in the order in which a `RateSplit` names them.
    public let entries: [Entry]

    /// Creates the key beside what is open, or nil when no rate is.
    ///
    /// It goes as soon as the rate closes, so its numbers never become those of another period
    /// while they fade.
    init?(_ state: OpenState, at day: Day, _ facts: Facts, _ formats: Formats) {
        guard let unit = state.unitOfRate else { return nil }
        let period = Period(unit, containing: day)
        let kinds = facts.records(of: period.days, for: .attendance)
            .map { $0.compactMap(\.attendance) }
        name = facts.name(of: period, formats)
        entries = DayRecord.Attendance.inOrder.map { kind in
            let count = kinds.map { days in
                formats.dates.number(days.count { $0 == kind })
            }
            return Entry(id: kind, name: kind.name, count: count)
        }
    }
}
