import HoursScreen

extension OthersRow {
    /// Returns the width that the period and a line need at most, whatever the hours of the moment
    /// are.
    static func width(
        of line: OtherCalendars.Line,
        among known: OtherCalendars,
        text: Double,
        _ widths: TextWidths,
    ) -> Double {
        let figures = line.figures.map { figure in
            let name = width(ofName: figure.name, text: text, widths)
            let hours = widestHours(of: figure, known.widestHours(of: figure))
            return side
                + (figure.isOpen && !known.isPaged
                    ? name + OtherCalendarText.sign : min(name, OtherCalendarText.widest))
                + OtherCalendarText.gap + width(of: hours, .semibold, text: text, widths) + side
        }
        return width(ofPeriodIn: known, text: text, widths) + figures.reduce(0, +)
            + (line.figures.count < known.all.count ? rest : 0)
    }

    /// Returns the width that the word for the work needs between the period and the calendars.
    static func width(of work: WorkEntry, text: Double, _ widths: TextWidths) -> Double {
        side + width(ofName: work.text, text: text, widths)
            + (work.isOpen ? OtherCalendarText.sign : 0) + side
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
