extension DayRecord {
    /// Creates the record of a day, without the figures that a missing calendar could change.
    init(of day: Day, in index: EventIndex, rules: EvaluationRules) {
        let dayOff = index.daysOff[day]
        self.init(
            day: day,
            actual: index.actual(on: day),
            withCommute: index.withCommute(on: day),
            target: Self.target(on: day, isOff: dayOff != nil, rules: rules),
            dayOff: dayOff,
            attendance: Self.attendance(on: day, in: index, rules: rules),
            events: index.events(on: day),
        )
    }

    private static func target(on day: Day, isOff: Bool, rules: EvaluationRules) -> Duration? {
        guard rules.knows(.targetHours), day.weekday.isWorkingDay,
            let weekly = rules.targets.target(on: day)
        else { return nil }
        return isOff ? .zero : weekly / Weekday.workingDayCount
    }

    private static func attendance(
        on day: Day,
        in index: EventIndex,
        rules: EvaluationRules,
    ) -> Attendance? {
        guard rules.countsDaysOnSite else { return nil }
        let attendance = index.attendance(on: day)
        // A commute makes a day one on site even when it is off, so no calendar can change that.
        return rules.countsAttendance || attendance == .onSite ? attendance : nil
    }
}
