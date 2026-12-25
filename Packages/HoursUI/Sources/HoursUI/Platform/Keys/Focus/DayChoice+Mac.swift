#if os(macOS)
    import HoursCore
    import HoursScreen

    /// The day that the keys have reached in an opened week.
    struct DayChoice {
        /// The weekday that a key or a click has led to, or nil as long as none has.
        ///
        /// It stays the same in each week that the strip goes to.
        private var weekday: Weekday?

        /// Returns the row that Space or Return opens or closes.
        ///
        /// - Parameters:
        ///   - rows: The rows that are seen.
        ///   - today: The day to begin with.
        /// - Returns: The row, or nil when none is seen.
        func row(in rows: [DayPlace], today: Day) -> DayPlace? {
            let chosen = rows.first { $0.id.weekday == weekday }
            return chosen ?? rows.first { $0.id == today } ?? rows.first
        }

        /// Goes from a row to one below it, or above it for a negative number.
        ///
        /// At the ends, it stays where it is.
        mutating func go(_ count: Int, from row: DayPlace, in rows: [DayPlace]) {
            guard let index = rows.firstIndex(where: { $0.id == row.id }) else { return }
            weekday = rows[min(max(index + count, 0), rows.count - 1)].id.weekday
        }

        /// Goes to the day whose events open, and stays there when they close.
        mutating func follow(_ shownDay: Day?) {
            weekday = shownDay?.weekday ?? weekday
        }
    }
#endif
