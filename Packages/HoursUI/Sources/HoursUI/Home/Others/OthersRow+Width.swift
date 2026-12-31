import HoursScreen

extension OthersRow {
    /// Returns the width that the period and a line need at most, whatever the hours of the moment
    /// are.
    ///
    /// Where the line is a single button, its sign has its place at the end.
    static func width(
        of line: OtherCalendars.Line,
        among known: OtherCalendars,
        text: Double,
        _ widths: TextWidths,
    ) -> Double {
        let figures = line.figures.map { figure in
            let name = min(
                width(ofName: figure.name, text: text, widths),
                OtherCalendarText.widest,
            )
            return width(of: figure, named: name, among: known, text: text, widths)
        }
        let isWhole = line.figures.count == known.all.count
        // The space behind the last calendar also lies between it and the sign.
        let sign = known.isPaged ? 0 : OthersSign.room + (isWhole ? end - side : 0)
        return width(ofPeriodIn: known, text: text, widths) + figures.reduce(0, +)
            + (isWhole ? 0 : rest) + sign
    }

    /// Returns the width that the period and the only one that stands there need with its whole
    /// name.
    static func width(
        ofOnly figure: OtherCalendarFigure,
        among known: OtherCalendars,
        text: Double,
        _ widths: TextWidths,
    ) -> Double {
        let name = width(ofName: figure.name, text: text, widths)
        return width(ofPeriodIn: known, text: text, widths)
            + width(of: figure, named: name, among: known, text: text, widths)
            + (known.leadsToList ? OtherCalendarText.sign : 0) + OthersSign.room + end - side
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

    /// Returns the width of a calendar whose name has some room.
    private static func width(
        of figure: OtherCalendarFigure,
        named name: Double,
        among known: OtherCalendars,
        text: Double,
        _ widths: TextWidths,
    ) -> Double {
        let hours = widestHours(of: figure, known.widestHours(of: figure))
        return side + name + OtherCalendarText.gap
            + width(of: hours, .semibold, text: text, widths) + side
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
