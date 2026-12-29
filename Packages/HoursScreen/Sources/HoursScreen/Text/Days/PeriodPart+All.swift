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
        case .hours, .work, .others, .settings:
            return hours(of: nil, in: period, at: day, facts, formats)
        case .other(let calendar, _):
            return hours(of: calendar, in: period, at: day, facts, formats)
        case .attendance(.year): return rates(of: period, at: day, facts, formats)
        case .attendance, .remaining: return nil
        }
    }

    /// Returns the hours of an other calendar, or the actual hours without one, in the parts of a
    /// month or a year.
    private static func hours(
        of calendar: CalendarID?,
        in period: Period,
        at day: Day,
        _ facts: Facts,
        _ formats: Formats,
    ) -> Slot<[Self]> {
        facts.hours(of: calendar, in: period, of: period)
            .settled {
                period.parts.map { part in
                    let hours = facts.hours(of: calendar, in: part, of: period)
                    let text = hours.map { formats.hours(ofPartOf: period, $0) }
                    let words =
                        calendar == nil
                        ? spokenActual(text.content, in: part, of: period, facts, formats)
                        : text.content.map(formats.spoken) ?? Wording.OtherCalendars.spokenNoHours
                    let name = facts.spokenName(of: part, in: period, formats)
                    let figure = (value: text, spoken: Wording.sentence(name, [words]))
                    return Self(part, figure, at: day, facts, formats)
                }
            }
    }

    /// Returns what VoiceOver says for the actual hours of a part, or for a part without any.
    ///
    /// The strip has a dash for each part without hours. Only VoiceOver says that one is off as a
    /// whole, as it does for the figure of this week or month.
    private static func spokenActual(
        _ hours: String?,
        in part: Period,
        of period: Period,
        _ facts: Facts,
        _ formats: Formats,
    ) -> String {
        // With hours it cannot be off, and most parts of a year have some.
        guard hours == nil, facts.isOff(on: part.days.clamped(to: period.days)) else {
            let text = hours ?? formats.hours(ofPartOf: period, .zero)
            return Wording.Hours.spokenActual(formats.spoken(hours: text))
        }
        return Wording.Hours.spokenOff
    }

    /// Returns the attendance rates of the months of a year, without the sign behind the number.
    private static func rates(
        of year: Period,
        at day: Day,
        _ facts: Facts,
        _ formats: Formats,
    ) -> Slot<[Self]> {
        facts.rate(of: year)
            .settled {
                year.parts.map { month in
                    let text = facts.rate(of: month).map(formats.hours.percent)
                    let noDays = facts.noDays(in: month).lowercased()
                    let words = text.content.map(Wording.Rate.spoken) ?? noDays
                    let name = facts.spokenName(of: month, in: year, formats)
                    let figure = (value: text, spoken: Wording.sentence(name, [words]))
                    return Self(month, figure, at: day, facts, formats)
                }
            }
    }
}
