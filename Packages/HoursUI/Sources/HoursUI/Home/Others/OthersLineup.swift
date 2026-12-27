import CoreGraphics
import HoursScreen

/// What has room in the line of the other calendars, and what gives way to the whole name of the
/// one that is open.
struct OthersLineup: Equatable {
    /// How many of the calendars and the word for the work always stand there, if need be with
    /// short names.
    private static let least = 2

    /// The calendars, or nil when there are none and the work stands there alone.
    let line: OtherCalendars.Line?
    /// Whether the period stands in front of them.
    let hasPeriod: Bool
    /// The word for the work, or nil when there is none or no room for it.
    let work: WorkEntry?
    /// The room for the name of the open calendar, or nil when the line has room for all of it.
    ///
    /// It does not change with the hours, so the name always ends with the same letter.
    let room: Double?
    /// The room for the dots before the names, or nil where the number of the others opens the list
    /// of all, which has them.
    private(set) var dots: CalendarCell.Space?

    /// Whether this number leads to the next ones, and what is open has a line below its name in
    /// place of a sign.
    var isPaged: Bool { dots != nil }

    /// The calendars that the line names.
    var figures: [OtherCalendarFigure] { line?.figures ?? [] }
    /// What is open among all of this, or nil.
    var opened: OpenInLine? {
        work?.isOpen == true
            ? .work : figures.first(where: \.isOpen).map { .calendar($0.id) }
    }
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
    /// Finds the line with the most calendars that fit.
    ///
    /// The widths of the texts tell it. To lay out every line in each frame would take longer than
    /// a frame when there are many calendars.
    ///
    /// Where the open calendar needs more room, the calendars behind it leave the line first, then
    /// the work and then the period.
    ///
    /// - Parameters:
    ///   - known: The calendars.
    ///   - space: The width for the whole line.
    ///   - text: How much larger than by default the device shows text.
    ///   - widths: Measures the texts.
    @MainActor
    init?(of known: OtherCalendars, in space: Double, text: Double, _ widths: TextWidths) {
        let hasOpen = known.all.contains(where: \.isOpen)
        let least = hasOpen ? 1 : min(Self.least - (known.work == nil ? 0 : 1), known.all.count)
        let lines = known.lines.filter { $0.figures.count >= least }
        let work = known.work.map { OthersRow.width(of: $0, text: text, widths) } ?? 0
        let width = { OthersRow.width(of: $0, among: known, text: text, widths) }
        guard let shortest = lines.last else {
            guard let alone = known.work else { return nil }
            self.init(line: nil, hasPeriod: true, work: alone, room: nil)
            return
        }
        let open = shortest.figures.first(where: \.isOpen)
        if let line = lines.first(where: { width($0) + work <= space }) {
            self.init(line: line, hasPeriod: true, work: known.work, room: nil)
        } else if let open, width(shortest) > space {
            // Without the period, the row begins where the calendar does.
            let period = OthersRow.width(ofPeriodIn: known, text: text, widths) + OthersRow.side
            let missing = width(shortest) - period - space
            let name = OthersRow.width(ofName: open.name, text: text, widths)
            let room = missing > 0 ? max(name - missing, 0) : nil
            self.init(line: shortest, hasPeriod: false, work: nil, room: room)
        } else {
            let hasWork = open == nil
            self.init(
                line: shortest,
                hasPeriod: true,
                work: hasWork ? known.work : nil,
                room: nil,
            )
        }
    }
}
