import HoursCore

/// A week of an opened month or a month of an opened year.
public struct PeriodPart: Hashable, Sendable {
    /// The name, for a week with its dates.
    public let name: PeriodName
    /// The hours or the attendance rate, such as “16”.
    public let value: Slot<String>
    /// Whether the person reads this part at the moment.
    public let isSelected: Bool
    /// Whether today lies in it.
    public let isCurrent: Bool
    /// The sentence that VoiceOver speaks.
    public let spoken: String
    /// What a tap does.
    public let step: Step

    private init(
        _ part: Period,
        _ figure: (value: Slot<String>, spoken: String),
        at day: Day,
        _ facts: Facts,
        _ formats: Formats,
    ) {
        let today = facts.moment.today
        name = facts.name(of: part, formats)
        value = figure.value
        isSelected = part.days.contains(day)
        isCurrent = part.days.contains(today)
        spoken = Wording.sentence(name.spoken, [figure.spoken])
        step = .visit(week: Weeks.number(of: Weeks.anchor(of: part, today: today)))
    }

    /// Returns the actual hours of the weeks of a month or the months of a year.
    ///
    /// A week counts only its days in the month. Months stand side by side in whole hours.
    static func hours(
        of period: Period,
        at day: Day,
        _ facts: Facts,
        _ formats: Formats,
    ) -> Slot<[Self]> {
        let write = period.unit == .year ? formats.hours.wholeHours : formats.hours.hours
        return facts.records(of: period.days)
            .map { records in
                period.parts.map { part in
                    let days = records.filter { part.days.contains($0.day) }
                    let hours = days.map(\.actual).reduce(.zero, +)
                    let text = write(hours)
                    let figure = (
                        value: hours == .zero ? Slot.nothing : .known(text),
                        spoken: Wording.Hours.spokenActual(formats.spoken(hours: text)),
                    )
                    return Self(part, figure, at: day, facts, formats)
                }
            }
    }

    /// Returns the attendance rates of the months of a year, without the sign behind the number.
    static func rates(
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
                    let figure = (
                        value: Slot(text, withheldBy: nil),
                        spoken: text.map(Wording.Rate.spoken)
                            ?? facts.noDays(in: month).lowercased(),
                    )
                    return Self(month, figure, at: day, facts, formats)
                }
            }
    }
}

extension Period {
    /// The weeks that hold a day of a month, or the months of a year.
    var parts: [Self] {
        unit == .year
            ? (days.lowerBound.month...days.upperBound.month)
                .map { Self(.month, containing: $0.first) }
            : Weeks.touching(self).map(Weeks.week)
    }
}
