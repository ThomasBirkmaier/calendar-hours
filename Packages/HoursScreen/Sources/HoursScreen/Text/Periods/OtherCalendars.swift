import HoursCore

/// The calendars without a role and their hours in the period that is on show.
public struct OtherCalendars: Hashable, Sendable {
    /// The name of the period whose hours these are.
    public let name: PeriodName
    /// All calendars, the one with the most hours in the year first, or none in a year without any
    /// of them, in which their open list can still be closed.
    public let all: [OtherCalendarFigure]
    /// The calendars in ever shorter lines, each with at least one of them.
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

    /// Creates the calendars beside what is open, or nil when there are none and no list of them
    /// is open, or when something else stands in their place.
    init?(beside state: OpenState, at day: Day, _ facts: Facts, _ formats: Formats) {
        let open = state.open
        guard let unit = Self.unit(beside: open), let evaluation = facts.evaluation.content,
            let calendars = facts.snapshot.content?.calendars
        else { return nil }
        let period = Period(unit, containing: day)
        let periodName = facts.name(of: period, formats)
        let report = facts.summary(of: period).map(formats.report)
        let named = evaluation.otherCalendars(
            among: calendars,
            in: Period(.week, containing: day),
            Period(.year, containing: day),
        )
        // A calendar whose events are open stays, also in a year without any of them.
        let opened = calendars.filter { open == .other($0.id, unit) && !named.contains($0) }
        let figures = (named + opened)
            .map { OtherCalendarFigure($0, in: periodName, beside: open, report, formats) }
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
