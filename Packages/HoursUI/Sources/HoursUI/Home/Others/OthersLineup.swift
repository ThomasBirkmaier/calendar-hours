import CoreGraphics
import HoursScreen

/// What has room in the line of the other calendars.
struct OthersLineup: Equatable {
    /// How many of the calendars always stand there, if need be with short names.
    private static let least = 2

    /// The calendars, or nil when there are none and the work stands there alone.
    let line: OtherCalendars.Line?
    /// The one that has the line for itself, or nil.
    ///
    /// It is the work without any other calendar, or the one whose titles are open or have given
    /// way to the list.
    let only: OtherCalendarFigure?
    /// Whether the period stands in front of them.
    let hasPeriod: Bool
    /// The room for the name of the only one, or nil when the line has room for all of it.
    ///
    /// It does not change with the hours, so the name always ends with the same letter.
    let room: Double?
    /// Whether a tap on the line leads to the choice of another one, so that the open one has a
    /// sign for it.
    let hasChoice: Bool
    /// The room for the dots before the names, or nil where a tap on the line opens the list of
    /// all, which has them.
    private(set) var dots: CalendarCell.Space?

    /// Whether the number of the others leads to the next ones, and what is open has a line below
    /// its name in place of a sign.
    var isPaged: Bool { dots != nil }
    /// Whether one of them has the line for itself.
    var isAlone: Bool { only != nil }

    /// Those that the line names.
    var figures: [OtherCalendarFigure] { only.map { [$0] } ?? line?.figures ?? [] }
    /// What says how many it leaves out, or nil when it names each one and beside the only one.
    var rest: TapText? { isAlone ? nil : line?.rest }
    /// The one among them whose titles are open, or nil.
    var opened: TitleSource? { figures.first(where: \.isOpen)?.id }
}

extension HomeMeasures {
    /// Returns what has room in the line of the calendars, or nil when there is nothing.
    @MainActor
    func lineup(of others: OtherCalendars, _ widths: TextWidths) -> OthersLineup? {
        if others.isPaged {
            OthersLineup(
                pageOf: others,
                with: calendarDots,
                on: places,
                in: boxOfLine.width,
                widths,
            )
        } else {
            OthersLineup(of: others, in: boxOfLine.width, text: text, widths)
        }
    }
}

extension OthersLineup {
    /// Finds the line with the most calendars that fit, or the only one that stands there.
    ///
    /// The widths of the texts tell it. To lay out every line in each frame would take longer than
    /// a frame when there are many calendars.
    ///
    /// The only one keeps the line to itself while the list takes the place of its titles. Where it
    /// needs more room, the period gives way.
    ///
    /// - Parameters:
    ///   - known: The calendars.
    ///   - space: The width for the whole line.
    ///   - text: How much larger than by default the device shows text.
    ///   - widths: Measures the texts.
    @MainActor
    init?(of known: OtherCalendars, in space: Double, text: Double, _ widths: TextWidths) {
        let marked = known.listed.first(where: \.isMarked)
        guard let only = marked ?? (known.all.isEmpty ? known.work : nil) else {
            let least = min(Self.least, known.all.count)
            let lines = known.lines.filter { $0.figures.count >= least }
            let fits = { OthersRow.width(of: $0, among: known, text: text, widths) <= space }
            guard let line = lines.first(where: fits) ?? lines.last else { return nil }
            self.init(line: line, only: nil, hasPeriod: true, room: nil, hasChoice: true)
            return
        }
        let whole = OthersRow.width(ofOnly: only, among: known, text: text, widths)
        // Without the period, the row begins where the calendar does.
        let period = OthersRow.width(ofPeriodIn: known, text: text, widths) + OthersRow.side
        let missing = whole - period - space
        let name = OthersRow.width(ofName: only.name, text: text, widths)
        self.init(
            line: known.lines.first,
            only: only,
            hasPeriod: whole <= space,
            room: missing > 0 ? max(name - missing, 0) : nil,
            hasChoice: known.leadsToList,
        )
    }
}
