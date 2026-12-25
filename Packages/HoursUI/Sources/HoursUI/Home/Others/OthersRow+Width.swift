import HoursScreen

extension OthersRow {
    private static let widestDigit = "8"

    /// Returns the width that a line needs at most, whatever the hours of the moment are.
    static func width(
        of line: OtherCalendars.Line,
        among known: OtherCalendars,
        text: Double,
        _ widths: TextWidths,
    ) -> Double {
        let figures = line.figures.map { figure in
            let name = width(ofName: figure.name, text: text, widths)
            // Nothing moves in a week in which the open calendar has more hours than usual.
            let widest = (figure.isOpen ? widestDigit : "") + known.widestHours
            let hours = widestHours(of: figure, widest)
            return side
                + (figure.isOpen
                    ? name + OtherCalendarText.sign : min(name, OtherCalendarText.widest))
                + OtherCalendarText.gap + width(of: hours, .semibold, text: text, widths) + side
        }
        return width(ofPeriodIn: known, text: text, widths) + figures.reduce(0, +)
            + (line.rest == nil ? 0 : rest)
    }

    /// Returns the width that the name of the period needs in front of the calendars.
    static func width(
        ofPeriodIn known: OtherCalendars,
        text: Double,
        _ widths: TextWidths,
    ) -> Double {
        width(ofName: known.name.title, text: text, widths) + side
    }

    /// Returns the width of a whole name.
    static func width(ofName name: String, text: Double, _ widths: TextWidths) -> Double {
        width(of: name, .regular, text: text, widths)
    }

    /// Returns the width of a word, for which a view goes up to the next pixel.
    private static func width(
        of word: String,
        _ weight: HoursScreen.TextStyle.Weight,
        text: Double,
        _ widths: TextWidths,
    ) -> Double {
        widths.width(of: word, size: HomeDesign.Size.small * text, weight: weight).rounded(.up)
    }

    /// Returns the hours of a calendar with the width that is kept free for them.
    private static func widestHours(of figure: OtherCalendarFigure, _ widest: String) -> String {
        let hours = figure.hours.text ?? ""
        return hours.count > widest.count ? hours : widest
    }
}
