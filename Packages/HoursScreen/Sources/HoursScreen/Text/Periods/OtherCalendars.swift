import HoursCore

/// The other calendars and their hours in the period that is on show, behind the word that
/// opens the titles of the work.
public struct OtherCalendars: Hashable, Sendable {
    /// The name of the period whose hours these are.
    public let name: PeriodName
    /// The word that opens the titles of the work, or nil in a week, at rest, beside the list of
    /// all calendars, where the days of the week always stand and while the hours are withheld.
    public let work: WorkEntry?
    /// All calendars, the one with the most hours in the year first, or none in a year without any
    /// of them, in which their open list can still be closed and the work opened.
    public let all: [OtherCalendarFigure]
    /// The calendars in ever shorter lines, each with at least one of them, or none without any.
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
    /// Whether the number of the others leads to the next ones, and not to the list of all.
    ///
    /// Then a calendar that is open shows its events in the days of the week. So nothing takes the
    /// place of the line, which has no sign that closes it.
    public var isPaged: Bool { turns != nil }
    /// How many pages of them have been turned, or nil where the number of the others opens the
    /// list of all.
    let turns: Int?
    let formats: Formats
    private let widestOfOpen: String

    /// Creates the calendars with their hours in a period, or nil when there are none, no list of
    /// them is open and the work has no word beside them.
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
        let summary = facts.summary(of: period)
        let named = evaluation.otherCalendars(
            among: calendars,
            in: Period(.week, containing: day),
            Period(.year, containing: day),
        )
        // A calendar whose titles are open stays, also in a year without any of them.
        let opened = calendars.filter { open == .other($0.id, unit) && !named.contains($0) }
        let namesakes = facts.namesakes
        let figures = (named + opened)
            .map { calendar in
                OtherCalendarFigure(
                    calendar,
                    among: namesakes,
                    in: periodName,
                    beside: open,
                    summary,
                    formats,
                )
            }
        let list = Place.Open.others(unit)
        let knowsWork = facts.cause?.ofActualHours == nil
        let entry =
            turns == nil && knowsWork ? WorkEntry(beside: open, in: periodName) : nil
        guard !figures.isEmpty || open == list || entry != nil else { return nil }
        name = periodName
        work = entry
        all = figures
        self.turns = turns
        self.formats = formats
        lines = Self.lines(of: figures, unit, formats, isPage: turns != nil)
        let widest = { Design.OtherCalendars.widestHours(in: unit, isOpen: $0) }
        widestHours = formats.hours.hours(widest(false))
        widestOfOpen = formats.hours.hours(widest(true))
        closing = open == list ? Self.closing(list, of: periodName) : nil
    }

    private static func closing(_ list: Place.Open, of name: PeriodName) -> TapText {
        TapText(
            text: name.title,
            spoken: Wording.OtherCalendars.closeList,
            tap: .step(.tap(list)),
        )
    }

    /// Returns hours as wide as those of one of the calendars become.
    ///
    /// The open one has a digit more, so its name is cut at the same letter in every week.
    public func widestHours(of figure: OtherCalendarFigure) -> String {
        figure.isOpen ? widestOfOpen : widestHours
    }
}
