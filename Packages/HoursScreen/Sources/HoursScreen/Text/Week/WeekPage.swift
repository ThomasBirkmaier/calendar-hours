import HoursCore

/// What the home screen says about a week.
///
/// The other pages follow it: a value made from the facts of a moment, the day that the person
/// reads and the formats of the device.
public struct WeekPage: Hashable, Sendable {
    /// The name of the week with its dates.
    public let name: PeriodName
    /// The actual hours and the target hours.
    public let hours: HoursFigure
    /// Whether the week holds no actual hours, so that their figure steps back.
    public let isEmpty: Bool
    /// The actual hours minus the target hours.
    ///
    /// Only the opened week shows it. It opens nothing, because it follows from the figures beside
    /// it.
    public let difference: Slot<SpokenText>
    /// What stands above the attendance rate, or nil while a cause withholds the rate.
    public let shareTitle: String?
    /// The attendance rate.
    public let share: ShareFigure
    /// The days that the rate is made of, which stand beside it as long as a rate is open.
    public let split: ShareSplit
    /// What stands below the line of the week, or nil when there is nothing to say.
    public let note: Note?

    /// Creates the page of the week that a day lies in.
    ///
    /// - Parameters:
    ///   - day: A day of the week. While the strip runs, it is the one under the cursor.
    ///   - facts: What is known.
    ///   - formats: How the device writes numbers and dates.
    init(of day: Day, _ facts: Facts, _ formats: Formats) {
        let week = Period(.week, containing: day)
        let summary = facts.summary(of: week)
        name = PeriodName(week, today: facts.moment.today, format: formats.dates)
        hours = HoursFigure(of: week, name, facts, formats)
        isEmpty = summary.content?.actual == .zero
        difference = summary.flatMap { [name] summary in
            Slot(Self.difference(summary, name, formats), withheldBy: facts.cause)
        }
        share = ShareFigure(of: week, name, facts, formats)
        split = ShareSplit(of: week, name, facts, formats)
        shareTitle = if case .withheld = share.percent { nil } else { Wording.Share.title }
        note = Note(week, facts)
    }

    /// Returns the difference of a week with a name, or nil when one of its parts is absent.
    private static func difference(
        _ summary: HoursSummary,
        _ name: PeriodName,
        _ formats: Formats,
    ) -> SpokenText? {
        guard let actual = summary.actual, let target = summary.target else { return nil }
        let excess = formats.hours.shownDifference(actual, target)
        let amount = formats.spoken(hours: formats.hours.hours(max(excess, .zero - excess)))
        let statement =
            if excess > .zero {
                Wording.Hours.spokenOver(amount)
            } else if excess < .zero {
                Wording.Hours.spokenUnder(amount)
            } else {
                Wording.Hours.spokenEven
            }
        return SpokenText(
            text: formats.hours.difference(actual, target),
            spoken: Wording.sentence(name.spoken, [statement]),
        )
    }
}
