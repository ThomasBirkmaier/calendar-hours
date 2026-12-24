import HoursCore

/// The calendars without a role and their hours in the period that is on show.
public struct OtherCalendars: Hashable, Sendable {
    /// The name of the period whose hours these are.
    public let name: PeriodName
    /// All calendars, the one with the most hours in the year first.
    public let all: [OtherCalendarFigure]
    /// The calendars in ever shorter lines, each with at least one of them.
    ///
    /// The first line that fits is shown. The width of a text is known only where it is drawn.
    public let lines: [Line]
    /// What closes the list of all calendars, or nil while only a line of them is on show.
    public let closing: TapText?
}

extension OtherCalendars {
    /// Creates the calendars beside what is open, or nil when there are none or something else
    /// stands in their place.
    init?(beside open: Place.Open?, at day: Day, _ facts: Facts, _ formats: Formats) {
        guard let unit = Self.unit(beside: open), let evaluation = facts.evaluation.content,
            let calendars = facts.snapshot.content?.calendars
        else { return nil }
        let period = Period(unit, containing: day)
        let periodName = PeriodName(period, today: facts.moment.today, format: formats.dates)
        let report = facts.summary(of: period).map(formats.report)
        let named = evaluation.otherCalendars(
            among: calendars,
            in: Period(.week, containing: day),
            Period(.year, containing: day),
        )
        // A calendar whose events are open stays, also in a year without any of them.
        let opened = calendars.filter { open == .other($0.id, unit) && !named.contains($0) }
        let figures = (named + opened)
            .map { OtherCalendarFigure($0, in: period, periodName, report, formats) }
        guard !figures.isEmpty else { return nil }
        name = periodName
        all = figures
        lines = (1...figures.count).reversed()
            .map { Line(of: $0, among: figures, open: open, unit, formats) }
        closing =
            open == .others(unit)
            ? TapText(
                text: periodName.title,
                spoken: Wording.OtherCalendars.closeList,
                tap: .step(.tap(.others(unit))),
            )
            : nil
    }

    /// Returns the length of the period whose hours stand beside what is open, or nil when the days
    /// of a week, a rate or the settings need the room.
    private static func unit(beside open: Place.Open?) -> Period.Unit? {
        switch open {
        case .hours(.week), .attendance, .settings: nil
        case .hours(let unit), .others(let unit), .other(_, let unit): unit
        case .remaining, .rules, nil: .week
        }
    }
}
