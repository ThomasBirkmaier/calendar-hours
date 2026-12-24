import HoursCore

extension WeekPage {
    /// What stands below the line of the week.
    ///
    /// It is one value, so two of them never compete for the same place.
    public enum Note: Hashable, Sendable {
        /// Why figures are withheld.
        case cause(CauseText)
        /// Why days are off, which says enough about an empty week.
        case daysOff([DaysOff])
        /// That the calendars hold nothing for the week.
        case empty(String)

        /// Creates the note of a week, or nil when there is nothing to say.
        init?(_ week: Period, _ facts: Facts) {
            if let cause = facts.cause {
                self = .cause(CauseText(cause))
                return
            }
            guard let records = facts.records(of: week.days).content else { return nil }
            let daysOff = DaysOff.all(in: records)
            if !daysOff.isEmpty {
                self = .daysOff(daysOff)
            } else if records.allSatisfy(\.events.isEmpty) {
                let isAhead = week.days.lowerBound > facts.moment.today
                self = .empty(
                    isAhead ? Wording.Week.nothingPlanned : Wording.Week.nothingRecorded
                )
            } else {
                return nil
            }
        }
    }
}
