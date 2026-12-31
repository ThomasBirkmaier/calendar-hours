import HoursCore

/// The other calendars and their hours in the period that is on show, and the work, which stands
/// first in their list.
public struct OtherCalendars: Hashable, Sendable {
    /// The name of the period whose hours these are.
    public let name: PeriodName
    /// The hours of the work, whose titles open as those of a calendar do, or nil while nobody
    /// knows them, where the days of the week always stand, and in a week at rest without any
    /// other calendar.
    public let work: OtherCalendarFigure?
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
    /// What a tap anywhere in their line does, or nil where each calendar opens by itself.
    ///
    /// It opens the list, also from the titles of one of them. Without any other calendar it opens
    /// and closes the titles of the work, because a list of one has nothing to choose.
    public let step: Step?
    /// What closes the list or the titles and leads back to the week with nothing open, or nil
    /// while only a line of calendars is on show.
    public let closing: TapText?
    /// Whether the list of all of them is open.
    public let isListed: Bool
    /// Whether the number of the others leads to the next ones, and not to the list of all.
    ///
    /// Then a calendar that is open shows its events in the days of the week. So nothing takes the
    /// place of the line, which has no sign that closes it.
    public var isPaged: Bool { turns != nil }
    /// All that the list names: the work and then the calendars.
    public var listed: [OtherCalendarFigure] { [work].compactMap(\.self) + all }
    /// The one whose titles are open, or nil.
    public var opened: OtherCalendarFigure? { listed.first(where: \.isOpen) }
    /// How many pages of them have been turned, or nil where a tap opens the list of all.
    let turns: Int?
    let formats: Formats
    private let widestOfOpen: String

    /// Creates the calendars with their hours in a period, or nil when there are none, no list of
    /// them is open and nothing leads to the titles of the work.
    ///
    /// - Parameters:
    ///   - unit: The length of the period.
    ///   - open: What is open.
    ///   - day: A day of the period.
    ///   - facts: What is known.
    ///   - formats: How the device writes numbers and dates.
    init?(
        in unit: Period.Unit,
        beside open: OpenCalendars,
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
        let namesakes = facts.namesakes
        let shown = open.shown(of: calendars, by: evaluation, at: day)
        let figures = shown.map { calendar in
            OtherCalendarFigure(
                calendar,
                among: namesakes,
                in: periodName,
                beside: open,
                summary,
                formats,
            )
        }
        isListed = open.open == .others(unit)
        let leadsToWork = !figures.isEmpty || unit != .week || open.isAny
        work =
            open.turns == nil && facts.knows(.actualHours) && leadsToWork
            ? OtherCalendarFigure(ofWorkIn: periodName, beside: open, summary, formats) : nil
        guard !figures.isEmpty || isListed || work != nil else { return nil }
        name = periodName
        all = figures
        turns = open.turns
        self.formats = formats
        lines = Self.lines(of: figures, unit, formats, isPage: open.turns != nil)
        let widest = { Design.OtherCalendars.widestHours(in: unit, isOpen: $0) }
        widestHours = formats.hours.hours(widest(false))
        widestOfOpen = formats.hours.hours(widest(true))
        let target = figures.isEmpty && !isListed ? Place.Open.work(unit) : .others(unit)
        step = open.turns == nil ? .tap(target) : nil
        closing = open.turns == nil && open.isAny ? Self.closing(periodName, isListed) : nil
    }

    /// Returns what closes the list of a period, or the titles.
    private static func closing(_ name: PeriodName, _ isListed: Bool) -> TapText {
        typealias Words = Wording.OtherCalendars
        return TapText(
            text: name.title,
            spoken: isListed ? Words.closeList : Words.closeTitles,
            tap: .step(.close),
        )
    }

    /// Returns hours as wide as those of one of the calendars become.
    ///
    /// The open one has a digit more, so its name is cut at the same letter in every week.
    public func widestHours(of figure: OtherCalendarFigure) -> String {
        figure.isOpen ? widestOfOpen : widestHours
    }

    /// Returns how many of all that the list names have no place on a page of it, such as “+3”, or
    /// nil when it shows each one.
    ///
    /// - Parameter shown: How many the page shows.
    /// - Returns: The number with a plus sign, or nil.
    public func rest(ofPageWith shown: Int) -> String? {
        let left = listed.count - shown
        return left > 0 ? Wording.more(formats.dates.number(left)) : nil
    }

    /// Returns what VoiceOver speaks for all of a line, which is one button.
    ///
    /// - Parameter line: The calendars that have room, or nil while none is seen.
    /// - Returns: The one whose titles are open with its hours, otherwise the period and all that
    ///   stands behind it.
    func spoken(showing line: Line?) -> String {
        if let shown = opened ?? (all.isEmpty ? work : nil) { return shown.spoken }
        let named = (line?.figures ?? all).map(\.spokenInLine)
        return Wording.sentence(name.spoken, named + [line?.rest?.spoken])
    }
}
