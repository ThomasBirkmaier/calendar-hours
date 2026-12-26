extension Evaluation {
    /// Returns the hours of each title in a period, the one with the most hours first.
    ///
    /// Those with the same hours follow the alphabet and then their texts, so no two titles ever
    /// change places. Where events with different titles overlap, the time counts for each title.
    ///
    /// - Parameters:
    ///   - calendar: A calendar without a role, or nil for the work events of all work calendars.
    ///   - period: The period. Of an event that goes beyond it only the part within it counts.
    /// - Returns: The titles, or none when not all days of the period are evaluated or, for the
    ///   work, a work calendar is missing.
    public func titles(of calendar: CalendarID?, in period: Period) -> [TitleHours] {
        let days = period.days
        guard covers(days), calendar != nil || record(of: days.lowerBound) != nil else { return [] }
        let whole = clock.interval(of: days)
        return titles[calendar, default: []]
            .compactMap { $0.hours(on: days, whole) }
            // Titles with the same hours keep their order, which is that of the alphabet.
            .sorted { $0.hours > $1.hours }
    }
}
