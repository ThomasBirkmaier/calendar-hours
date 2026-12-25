import HoursCore

extension StripTexts {
    /// Writes what the label of a pointer says.
    ///
    /// - Parameters:
    ///   - read: What the pointer reads.
    ///   - calendar: The calendar on the strip, or nil for the work.
    /// - Returns: All forms from the longest to the shortest, or nothing for a day of which there
    ///   is nothing to say.
    func forms(of read: Pointed, with calendar: CalendarID?) -> [[PointerText]] {
        switch read {
        case .week(let number):
            let days = Weeks.week(number).days
            let dates = PointerText(text: formats.dates.dates(days), kind: .word)
            let hours = calendar.map { self.hours(of: $0, on: days) } ?? hours(of: number)
            return hours.map { [dates] + $0 }
        case .day(let day):
            let date = PointerText(text: formats.dates.dateWithWeekday(day), kind: .word)
            return words(on: day).map { [date] + $0 }
        }
    }

    /// Returns the hours of a calendar on some days with its name, and without it.
    private func hours(
        of calendar: CalendarID,
        on days: ClosedRange<Day>,
    ) -> [[PointerText]] {
        let hours = facts.hours(of: calendar, on: days).map(formats.hours.hours).text
        let named = facts.snapshot.content?.calendars.first { $0.id == calendar }
        guard let hours, let named else { return [[]] }
        return [Wording.OtherCalendars.hours(hours, of: named.description.name), hours]
            .map { [PointerText(text: $0, kind: .figure)] }
    }

    /// Returns the actual hours of a week with its target and its attendance rate, then without
    /// the rate and at last alone.
    ///
    /// Without its work calendar nothing is known of it.
    private func hours(of week: Int) -> [[PointerText]] {
        guard let sums = facts.summary(of: Weeks.week(week)).content, sums.actual != nil
        else { return [[]] }
        guard sums.actual != .zero || sums.target != .zero else {
            return [[PointerText(text: DayRecord.Attendance.dayOff.name, kind: .figure)]]
        }
        let report = formats.report(sums)
        let hours = report.actual.map { PointerText(text: $0, kind: .figure) }
        let behind = report.target.map(Wording.Hours.behindActual) ?? Wording.Hours.unit
        let target = PointerText(text: behind, kind: .behindFigure)
        let rate = report.attendance
            .map { PointerText(text: Wording.Rate.percent($0), kind: .figure) }
        return [[hours, target, rate], [hours, target], [hours]].map { $0.compactMap(\.self) }
    }

    /// Returns what a day is, with its hours when it has any.
    ///
    /// The reason of a day off can be long, but not what kind of a reason it is.
    private func words(on day: Day) -> [[PointerText]] {
        guard let record = facts.records(of: day...day).content?.first else { return [] }
        let text = DayText(record, facts)
        let hours = facts.hours(of: nil, on: day...day).content.map(formats.hours.hoursOfDay)
        let behind = hours.map { [PointerText(text: $0, kind: .word)] } ?? []
        if let dayOff = text.dayOff {
            let reasons = [dayOff.title, dayOff.kind].compactMap(\.self)
                .map { [PointerText(text: $0, kind: .figure)] }
            return reasons.prefix(1).map { $0 + behind } + reasons
        }
        guard case .recorded(let place) = text.kind else {
            return hours.map { [[PointerText(text: $0, kind: .figure)]] } ?? []
        }
        let name = [PointerText(text: place.name, kind: .figure)]
        return [name + behind, behind.isEmpty ? name : behind]
    }
}
