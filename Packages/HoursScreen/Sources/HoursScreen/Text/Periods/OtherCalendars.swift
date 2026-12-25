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
    /// narrower hours than `widestHours` count with the width of these. In a wide window they are
    /// the lines of the first page, see `page(where:)`.
    public let lines: [Line]
    /// Hours as wide as they become in a period of this length, such as “88.8” in a month.
    ///
    /// With them, no calendar comes or goes while the strip runs and the figures change.
    public let widestHours: String
    /// What closes the list of all calendars, or nil while only a line of them is on show.
    public let closing: TapText?
    /// How many pages of them have been turned, or nil where the number of the others opens the
    /// list of all.
    let turns: Int?
    let formats: Formats

    /// Creates the calendars with their hours in a period, or nil when there are none and no list
    /// of them is open.
    ///
    /// - Parameters:
    ///   - unit: The length of the period.
    ///   - open: What is open.
    ///   - turns: How many pages have been turned, or nil where a tap opens the list.
    ///   - day: A day of the period.
    ///   - facts: What is known.
    ///   - formats: How the device writes numbers and dates.
    init?(
        in unit: Period.Unit,
        beside open: Place.Open?,
        turned turns: Int?,
        at day: Day,
        _ facts: Facts,
        _ formats: Formats,
    ) {
        guard let evaluation = facts.evaluation.content,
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
        self.turns = turns
        self.formats = formats
        lines = Self.lines(of: figures, unit, formats, isPage: turns != nil)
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
}
