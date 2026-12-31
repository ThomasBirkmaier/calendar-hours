import HoursCore

extension Facts {
    /// Whether a day with hours is known to be on site or at home, for somebody who uses days on
    /// site.
    var tellsDaysOnSite: Bool { countsDaysOnSite && knows(.timeWithCommute) }

    /// Returns whether no cause withholds a figure.
    func knows(_ figure: Figure) -> Bool { cause?.of(figure) == nil }

    /// Returns what the calendars say about each of some days.
    ///
    /// Without all work calendars they say nothing about any day.
    func records(of days: ClosedRange<Day>) -> Slot<[DayRecord]> {
        records(of: days, for: .actualHours)
    }

    /// Returns what the calendars say about each of some days, as soon as a figure that is made of
    /// them is certain.
    ///
    /// The hours of a day need only the work calendars, but what a day is needs all calendars with
    /// a role. Days that have not been read are on their way, whatever a cause withholds then.
    func records(of days: ClosedRange<Day>, for figure: Figure) -> Slot<[DayRecord]> {
        evaluation.flatMap { evaluation in
            guard evaluation.covers(days) else { return .waiting }
            let known = Slot.known(days.compactMap(evaluation.record))
            return cause?.of(figure).map(Slot.withheld) ?? known
        }
    }

    /// Returns whether the calendars hold nothing at all for some days, as far as anybody knows.
    func holdNothing(in records: [DayRecord]) -> Bool {
        cause == nil && records.allSatisfy { $0.events.isEmpty && $0.dayOff == nil }
    }

    /// Returns what a day is for the attendance rate, or nil at a weekend, for somebody who does
    /// not use days on site and as long as a missing calendar could make it another one.
    ///
    /// In the last two cases a record says nothing about it, which must not be taken for a day
    /// without one. A day on site is certain whatever is missing.
    func kind(of record: DayRecord) -> DayKind? {
        guard countsDaysOnSite else { return nil }
        let kind = DayKind(record, today: moment.today)
        return knows(.attendance) || kind == .recorded(.onSite) ? kind : nil
    }

    /// Returns the weekly target that counts on each working day of a week which has one, whether
    /// the day is off or not.
    func weeklyTargets(in week: Period) -> [Duration] {
        week.days.filter(\.weekday.isWorkingDay)
            .compactMap { reading.content?.rules.targets.target(on: $0) }
            .filter { $0 > .zero }
    }

    /// Returns the hours for which the line of a week has room without days on site beside it, or
    /// nil without a weekly target.
    ///
    /// The target of a week without a day off stands on it where that of a month and of a year
    /// stands on theirs. The settings alone say so, also while a calendar is missing.
    func wholeLine(of week: Period) -> Duration? {
        let targets = weeklyTargets(in: week)
        guard !targets.isEmpty else { return nil }
        // Each of them counts for a whole week, and a new one can begin in the middle of it.
        let hours = targets.reduce(.zero, +) / Design.Open.workingDays
        return hours / Design.HoursLine.target
    }
}

extension Facts {
    /// Returns the hours of a week or a month as a part of a longer period.
    ///
    /// - Parameters:
    ///   - calendar: An other calendar, or nil for the actual hours.
    ///   - part: The week or the month.
    ///   - period: The period. Only its days count, so its weeks add up to it.
    /// - Returns: The hours, or nothing when no event has any.
    func hours(
        of calendar: CalendarID?,
        in part: Period,
        of period: Period,
    ) -> Slot<Duration> {
        hours(of: calendar, on: part.days.clamped(to: period.days))
    }

    /// Returns the hours on some days.
    ///
    /// The strip and the pages both ask here for the figures of days, weeks and months, so none
    /// can differ from another one of the same time.
    ///
    /// - Parameters:
    ///   - calendar: An other calendar, or nil for the actual hours.
    ///   - days: The days.
    /// - Returns: The hours, or nothing when no event has any.
    func hours(of calendar: CalendarID?, on days: ClosedRange<Day>) -> Slot<Duration> {
        guard let calendar else {
            return records(of: days)
                .flatMap { records in
                    let hours = records.map(\.actual).reduce(.zero, +)
                    return hours == .zero ? .nothing : .known(hours)
                }
        }
        return evaluation.flatMap { evaluation in
            guard evaluation.covers(days) else { return .waiting }
            return Slot(evaluation.hours(of: calendar, on: days), withheldBy: nil)
        }
    }

    /// Returns the attendance rate of a period, or nothing when it has no recorded day.
    ///
    /// The strip and the pages both ask here for the rates of the months.
    func rate(of period: Period) -> Slot<AttendanceRate> {
        records(of: period.days, for: .attendance)
            .flatMap { _ in
                Slot(summary(of: period).content?.attendance, withheldBy: nil)
            }
    }
}
