import CoreGraphics
import HoursScreen

/// The calendars that have room beside one another, and what gives way to the whole name of the one
/// whose events are open.
struct OthersLineup: Equatable {
    /// How many calendars always stand there, if need be with short names.
    private static let least = 2

    /// The calendars.
    let line: OtherCalendars.Line
    /// Whether the period stands in front of them.
    let hasPeriod: Bool
    /// The room for the name of the open calendar, or nil when the line has room for all of it.
    ///
    /// It does not change with the hours, so the name always ends with the same letter.
    let room: Double?
}

extension HomeMeasures {
    /// Returns the calendars that fit in their line, or nil when there are none.
    @MainActor
    func lineup(of others: OtherCalendars, _ widths: TextWidths) -> OthersLineup? {
        OthersLineup(of: others, in: boxOfLine.width, text: text, widths)
    }
}

extension OthersLineup {
    /// Finds the line with the most calendars that fit.
    ///
    /// The widths of the texts tell it. To lay out every line in each frame would take longer than
    /// a frame when there are many calendars.
    ///
    /// - Parameters:
    ///   - known: The calendars.
    ///   - space: The width for the whole line.
    ///   - text: How much larger than by default the device shows text.
    ///   - widths: Measures the texts.
    @MainActor
    init?(of known: OtherCalendars, in space: Double, text: Double, _ widths: TextWidths) {
        let hasOpen = known.all.contains(where: \.isOpen)
        let least = hasOpen ? 1 : min(Self.least, known.all.count)
        let lines = known.lines.filter { $0.figures.count >= least }
        let width = { OthersRow.width(of: $0, among: known, text: text, widths) }
        guard let shortest = lines.last else { return nil }
        if let line = lines.first(where: { width($0) <= space }) {
            self.init(line: line, hasPeriod: true, room: nil)
        } else if let open = shortest.figures.first(where: \.isOpen) {
            // Without the period, the row begins where the calendar does.
            let period = OthersRow.width(ofPeriodIn: known, text: text, widths) + OthersRow.side
            let missing = width(shortest) - period - space
            let name = OthersRow.width(ofName: open.name, text: text, widths)
            let room = missing > 0 ? max(name - missing, 0) : nil
            self.init(line: shortest, hasPeriod: false, room: room)
        } else {
            self.init(line: shortest, hasPeriod: true, room: nil)
        }
    }
}
