import HoursScreen

extension OthersRow {
    /// How many calendars always stand there, if need be with short names.
    private static let least = 2

    /// Returns the line with the most calendars that fit.
    ///
    /// The widths of the texts tell it. To lay out every line in each frame would take longer than
    /// a frame when there are many calendars.
    ///
    /// - Parameters:
    ///   - known: The calendars.
    ///   - space: The width for the whole line.
    ///   - text: How much larger than by default the device shows text.
    ///   - widths: Measures the texts.
    /// - Returns: The line, or nil when there is no calendar.
    static func longestLine(
        of known: OtherCalendars,
        in space: Double,
        text: Double,
        _ widths: TextWidths,
    ) -> OtherCalendars.Line? {
        let lines = known.lines.filter { $0.figures.count >= min(least, known.all.count) }
        return lines.first { width(of: $0, among: known, text: text, widths) <= space }
            ?? lines.last
    }

    /// Returns the width that a line needs at most, whatever the hours of the moment are.
    static func width(
        of line: OtherCalendars.Line,
        among known: OtherCalendars,
        text: Double,
        _ widths: TextWidths,
    ) -> Double {
        // A view goes up to the next pixel with each of its texts.
        let width = { (word: String, weight: HoursScreen.TextStyle.Weight) in
            widths.width(of: word, size: HomeDesign.Size.small * text, weight: weight).rounded(.up)
        }
        let figures = line.figures.map { figure in
            let name = min(width(figure.name, .regular), OtherCalendarText.widest)
            let hours = width(widestHours(of: figure, known.widestHours), .semibold)
            return side + name + OtherCalendarText.gap + hours + side
        }
        let start = width(known.name.title, .regular) + side
        return start + figures.reduce(0, +) + (line.rest == nil ? 0 : rest)
    }

    /// Returns the hours of a calendar with the width that is kept free for them.
    private static func widestHours(of figure: OtherCalendarFigure, _ widest: String) -> String {
        let hours = figure.hours.text ?? ""
        return hours.count > widest.count ? hours : widest
    }
}
