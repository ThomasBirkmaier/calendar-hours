import HoursCore

/// What the home screen says about a week.
public struct WeekPage: Hashable, Sendable {
    /// The name of the week with its dates, which a window has as its title and its subtitle.
    public let name: PeriodName
    /// The actual hours and the target hours.
    public let hours: HoursFigure
    /// The actual hours minus the target hours, or nothing until the week is open and without
    /// actual hours, where it would only repeat the target hours.
    ///
    /// It opens nothing, because it follows from the figures beside it.
    public let difference: Slot<SpokenText>
    /// What stands above the attendance rate, or nil for somebody who does not use days on site and
    /// while a cause withholds the rate.
    ///
    /// Only a week has it: the rates of the month and the year stand below that of the week.
    public let rateTitle: String?
    /// The attendance rate, or nil for somebody who does not use days on site.
    public let onSite: OnSiteFigures?
    /// What stands below the line of the week, or nil when there is nothing to say.
    public let note: Note?
    /// The days with their hours.
    ///
    /// They are always there, because a finger can pull the week open at any time.
    public let days: Slot<[DayRow]>
    /// Whether the days are on show, because the week is open or because they always stand there
    /// and no settings have pressed them together.
    public let showsDays: Bool
    /// Whether they always stand there, where they say all of their events and open nothing.
    let daysStand: Bool
    /// The event that is read in one of them, or nil.
    let event: SpokenEvent?

    /// Creates the page of the week that a day lies in.
    ///
    /// - Parameters:
    ///   - day: A day of the week. While the strip runs, it is the one under the cursor.
    ///   - line: The week whose line stands above the note. It is another one for a moment when a
    ///     hand has taken the strip from a way of its own, because the line then only goes there.
    ///   - state: What is open.
    ///   - facts: What is known.
    ///   - formats: How the device writes numbers, dates and times.
    init(
        of day: Day,
        noteOf line: Period,
        _ state: OpenState,
        _ facts: Facts,
        _ formats: Formats,
    ) {
        let week = Period(.week, containing: day)
        let summary = facts.summary(of: week)
        name = facts.name(of: week, formats)
        hours = HoursFigure(of: name, state, facts, formats, saying: nil)
        difference =
            state.showsDays
            ? summary.flatMap { [name] summary in
                Slot(
                    Self.difference(summary, name, formats),
                    withheldBy: facts.cause?.of(.targetHours),
                )
            } : .nothing
        let rates = OnSiteFigures(of: name, state, facts, formats)
        onSite = rates
        rateTitle = rates.flatMap { rates in
            if case .withheld = rates.rate.percent { nil } else { Wording.Rate.title }
        }
        note = Note(line, state, facts, formats)
        days = DayRow.all(in: week, state, facts, formats)
        daysStand = state.daysStand
        showsDays = hours.isOpen || state.daysStand && !state.hidesDays
        event = SpokenEvent(state.event, of: state.open?.calendar, facts, formats)
    }

    /// Returns the difference of a week with a name, or nil when one of its parts is absent or
    /// nobody worked.
    private static func difference(
        _ summary: HoursSummary,
        _ name: PeriodName,
        _ formats: Formats,
    ) -> SpokenText? {
        guard let actual = summary.actual, actual > .zero, let target = summary.target else {
            return nil
        }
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
