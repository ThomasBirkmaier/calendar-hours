import HoursCore

extension PeriodPart {
    /// Returns the parts of the month or the year that the strip frames beside what is open.
    ///
    /// They tell of the open calendar, of the open rate or else of the work.
    ///
    /// - Returns: The parts, or nil when the strip frames a week or shows the days of a month.
    static func all(
        beside open: Place.Open?,
        at day: Day,
        _ facts: Facts,
        _ formats: Formats,
    ) -> Slot<[Self]>? {
        guard let open, open.unit != .week else { return nil }
        let period = Period(open.unit, containing: day)
        switch open {
        case .hours, .others, .settings: return hours(of: period, at: day, facts, formats)
        case .other(let calendar, _):
            return hours(of: calendar, in: period, at: day, facts, formats)
        case .attendance(.year): return rates(of: period, at: day, facts, formats)
        case .attendance, .remaining: return nil
        }
    }

    /// Returns the actual hours of the parts of a month or a year.
    ///
    /// A week counts only its days in the month. The strip has a dash for each part without hours,
    /// and only VoiceOver says that one is off as a whole, as beside its own figure.
    private static func hours(
        of period: Period,
        at day: Day,
        _ facts: Facts,
        _ formats: Formats,
    ) -> Slot<[Self]> {
        facts.records(of: period.days)
            .map { records in
                period.parts.map { part in
                    let hours = records.filter { part.days.contains($0.day) }
                        .map(\.actual)
                        .reduce(.zero, +)
                    let text = formats.hours(ofPartOf: period, hours)
                    let figure = (
                        value: hours == .zero ? Slot.nothing : .known(text),
                        spoken: facts.isOff(part)
                            ? Wording.Hours.spokenOff
                            : Wording.Hours.spokenActual(formats.spoken(hours: text)),
                    )
                    return Self(part, figure, at: day, facts, formats)
                }
            }
    }

    /// Returns the hours of an other calendar in the parts of a month or a year.
    private static func hours(
        of calendar: CalendarID,
        in period: Period,
        at day: Day,
        _ facts: Facts,
        _ formats: Formats,
    ) -> Slot<[Self]> {
        facts.evaluation.flatMap { evaluation in
            guard evaluation.covers(period.days) else { return .waiting }
            return .known(
                period.parts.map { part in
                    let days = part.days.clamped(to: period.days)
                    let hours = evaluation.hours(of: calendar, on: days)
                    let text = hours.map { formats.hours(ofPartOf: period, $0) }
                    let figure = (
                        value: Slot(text, withheldBy: nil),
                        spoken: text.map(formats.spoken) ?? Wording.OtherCalendars.spokenNoHours,
                    )
                    return Self(part, figure, at: day, facts, formats)
                }
            )
        }
    }

    /// Returns the attendance rates of the months of a year, without the sign behind the number.
    private static func rates(
        of year: Period,
        at day: Day,
        _ facts: Facts,
        _ formats: Formats,
    ) -> Slot<[Self]> {
        facts.certainRecords(of: year.days)
            .map { _ in
                year.parts.map { month in
                    let rate = facts.summary(of: month).content?.attendance
                    let text = rate.map(formats.hours.percent)
                    let noDays = facts.noDays(in: month).lowercased()
                    let figure = (
                        value: Slot(text, withheldBy: nil),
                        spoken: text.map(Wording.Rate.spoken) ?? noDays,
                    )
                    return Self(month, figure, at: day, facts, formats)
                }
            }
    }
}
