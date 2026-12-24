public import HoursCore

extension WeekLine {
    /// The hours of a day on the line.
    public struct Block: Hashable, Sendable, Identifiable {
        /// The day.
        public let id: Day
        /// The letter of its weekday, such as “M”.
        public let letter: String
        /// Where the hours begin.
        public let start: Double
        /// How long they are.
        public let length: Double
        /// Whether it is a day on site, which is filled.
        public let isOnSite: Bool

        /// Creates the block of a day at a place on the line.
        init(_ record: DayRecord, from beginning: Double, _ part: Double) {
            id = record.day
            letter = record.day.weekday.letter
            start = beginning
            length = part
            isOnSite = record.attendance == .onSite
        }
    }
}
