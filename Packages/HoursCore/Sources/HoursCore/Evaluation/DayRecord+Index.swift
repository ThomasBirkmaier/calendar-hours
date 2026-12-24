extension DayRecord {
    /// Creates the record of a day, without the figures that a missing calendar could change.
    init(of day: Day, in index: EventIndex, rules: EvaluationRules) {
        let dayOff = index.daysOff[day]
        self.init(
            day: day,
            actual: index.actual(on: day),
            target: Self.target(on: day, isOff: dayOff != nil, rules: rules),
            dayOff: dayOff,
            attendance: rules.known == .everything ? index.attendance(on: day) : nil,
            events: index.events(on: day),
        )
    }

    private static func target(on day: Day, isOff: Bool, rules: EvaluationRules) -> Duration? {
        guard rules.known == .everything, day.weekday.isWorkingDay,
            let weekly = rules.targets.target(on: day)
        else { return nil }
        return isOff ? .zero : weekly / Weekday.workingDayCount
    }
}
