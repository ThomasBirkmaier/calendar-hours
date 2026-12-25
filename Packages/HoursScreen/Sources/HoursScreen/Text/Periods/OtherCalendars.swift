import HoursCore

/// The calendars without a role and their hours in the period that is on show.
public struct OtherCalendars: Hashable, Sendable {
    /// The name of the period whose hours these are.
    public let name: PeriodName
    /// All calendars, the one with the most hours in the year first, or none while the list is open
    /// in a year without any.
    public let all: [OtherCalendarFigure]
    /// The calendars in ever shorter lines, each with at least one of them, or none in a year in
    /// which the open list has no calendar.
    ///
    /// The first line that fits is shown. The width of a text is known only where it is drawn, and
    /// narrower hours than `widestHours` count with the width of these.
    public let lines: [Line]
    /// Hours as wide as they become in a period of this length, such as “88.8” in a month.
    ///
    /// With them, no calendar comes or goes while the strip runs and the figures change.
    public let widestHours: String
    /// What closes the list of all calendars, or nil while only a line of them is on show.
    public let closing: TapText?
    /// What opens this list for somebody who does not see how many calendars the line leaves out,
    /// or nil while it is open or when a line names all of them anyway.
    let opening: TapText?

    /// Creates the calendars beside what is open, or nil when something else stands in their place
    /// or there are none and no open list that has to be closed.
    init?(beside state: OpenState, at day: Day, _ facts: Facts, _ formats: Formats) {
        let open = state.open
        guard let unit = Self.unit(beside: open), let evaluation = facts.evaluation.content,
            let calendars = facts.snapshot.content?.calendars
        else { return nil }
        let period = Period(unit, containing: day)
        let periodName = facts.name(of: period, formats)
        let summary = facts.summary(of: period)
        let named = evaluation.otherCalendars(
            among: calendars,
            in: Period(.week, containing: day),
            Period(.year, containing: day),
        )
        // A calendar whose events are open stays, also in a year without any of them.
        let opened = calendars.filter { open == .other($0.id, unit) && !named.contains($0) }
        let figures = (named + opened)
            .map { OtherCalendarFigure($0, in: periodName, beside: open, summary, formats) }
        let list = Place.Open.others(unit)
        guard !figures.isEmpty || open == list else { return nil }
        name = periodName
        all = figures
        lines = figures.indices.reversed()
            .map { Line(of: $0 + 1, among: figures, unit, formats) }
        widestHours = formats.hours.hours(Design.OtherCalendars.widestHours(in: unit))
        closing =
            open == list
            ? TapText(
                text: periodName.title,
                spoken: Wording.OtherCalendars.closeList,
                tap: .step(.tap(list)),
            )
            : nil
        opening =
            open != list && figures.count > Line.least
            ? TapText(Wording.OtherCalendars.openList, .step(.tap(list))) : nil
    }

    /// Returns the length of the period whose hours stand beside what is open, or nil when the days
    /// of a week, a rate or the settings need the room.
    private static func unit(beside open: Place.Open?) -> Period.Unit? {
        switch open {
        case .hours(.week), .attendance, .settings: nil
        case .hours(let unit), .others(let unit), .other(_, let unit): unit
        case .remaining, nil: .week
        }
    }
}
