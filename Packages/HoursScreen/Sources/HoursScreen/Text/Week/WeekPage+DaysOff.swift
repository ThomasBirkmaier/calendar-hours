public import HoursCore

extension WeekPage {
    /// Days of a week that are off for the same reason, one after the other.
    public struct DaysOff: Hashable, Sendable, Identifiable {
        /// The days, below which the reason stands.
        public let weekdays: [Weekday]
        /// The reason.
        public let reason: DayOffText
        /// The sentence that VoiceOver speaks, such as “Monday: Holiday, Whit Monday”.
        public let spoken: String

        /// The days, because the same reason can stand there twice.
        public var id: [Weekday] { weekdays }

        private init(_ days: [DayRecord], _ dayOff: DayOff) {
            weekdays = days.map(\.day.weekday)
            reason = DayOffText(dayOff)
            spoken = Wording.sentence(Wording.list(weekdays.map(\.name)), [reason.spoken])
        }

        /// Returns the days off of a week, from Monday on.
        ///
        /// Days with the same reason stand together, unless one with another reason lies between
        /// them.
        static func all(in week: [DayRecord]) -> [Self] {
            let groups = week.reduce(into: [[DayRecord]]()) { groups, record in
                guard let dayOff = record.dayOff else { return }
                if groups.last?.last?.dayOff == dayOff {
                    groups[groups.count - 1].append(record)
                } else {
                    groups.append([record])
                }
            }
            return groups.compactMap { days in days.first?.dayOff.map { Self(days, $0) } }
        }

        /// Returns the days off of a week with each reason once, in the order in which they begin.
        ///
        /// It is for a place where no reason stands below its days.
        static func byReason(in week: [DayRecord]) -> [Self] {
            let reasons = week.compactMap { $0.dayOff.map(DayOffText.init) }
            let known = reasons.enumerated()
                .filter { index, reason in !reasons.prefix(index).contains(reason) }
            return known.compactMap { _, reason in
                let days = week.filter { $0.dayOff.map(DayOffText.init) == reason }
                return days.first?.dayOff.map { Self(days, $0) }
            }
        }
    }
}
