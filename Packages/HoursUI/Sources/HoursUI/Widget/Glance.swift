import HoursCore
import HoursScreen

/// What a small or a round widget shows: one figure, a line below it and a few words.
///
/// `WidgetPage.glance` has all of it now and takes its place.
struct Glance: Equatable {
    /// The line below the figure.
    enum Line: Equatable {
        /// The days of a week.
        case week(WeekLine)
        /// The hours of a month.
        case hours(HoursLine)
        /// The days on site of a month.
        case onSite(OnSiteFigures)
    }

    /// The name of the period.
    let name: String
    /// What stands behind the name, or nil.
    let subject: String?
    /// The figure, or a word in its place.
    let figure: String
    /// Whether the figure says nothing yet, such as “0”.
    let isFaint: Bool
    /// What stands behind the figure, such as “/ 36”, or nil.
    let unit: String?
    /// The line, or nil without any.
    let line: Line?
    /// The remaining days or the target in the last line, or nil.
    let foot: String?
    /// Whether a cause stands in the place of the figure and of everything below it.
    let isWithheld: Bool
    /// The word at the foot of a round widget, or nil.
    let label: String?
    /// The sentence that VoiceOver speaks.
    let spoken: String

    /// The line as a bar.
    var lane: Lane? {
        switch line {
        case .week(let week): Lane(week)
        case .hours(let hours): Lane(hours, today: nil)
        case .onSite(let onSite): Lane(onSite)
        case nil: nil
        }
    }
}

extension Glance {
    /// Creates the hours of the week, or nil as long as a cause leaves all figures open.
    init?(weekOf page: WidgetPage) {
        guard let row = page.rows.first else { return nil }
        self.init(
            name: row.name.title,
            subject: nil,
            figure: row.hours.text ?? "",
            isFaint: row.isFaint,
            unit: row.hours.behindActual,
            line: row.week.map(Line.week),
            foot: nil,
            isWithheld: false,
            label: row.hours.behindActual,
            spoken: page.spoken,
        )
    }

    /// Creates the days on site of the month, or nil as long as a cause leaves all figures open.
    ///
    /// For somebody who does not use days on site they are the hours of the month.
    init?(monthOf page: WidgetPage) {
        guard let row = page.rows.first(where: { $0.id == .month }) else { return nil }
        if let onSite = row.onSite {
            self.init(row, onSite, isWithheld: page.note != nil)
        } else {
            self.init(row)
        }
    }

    private init(_ row: WidgetPage.Row, _ onSite: OnSiteFigures, isWithheld: Bool) {
        self.init(
            name: row.name.title,
            subject: WidgetWords.onSite,
            figure: onSite.rate.percent.text ?? "",
            isFaint: onSite.rate.percent.content == nil,
            unit: nil,
            line: .onSite(onSite),
            foot: onSite.remaining?.text,
            isWithheld: isWithheld,
            label: WidgetWords.onSite,
            // The widget speaks the cause itself.
            spoken: isWithheld ? row.name.spoken : onSite.rate.spoken,
        )
    }

    private init(_ row: WidgetPage.Row) {
        self.init(
            name: row.name.title,
            subject: nil,
            figure: row.hours.text ?? "",
            isFaint: row.isFaint,
            unit: row.hours.behindActual.map { _ in WidgetWords.hours },
            line: row.line.map(Line.hours),
            foot: row.hours.target.content.map(WidgetWords.target),
            isWithheld: false,
            label: WidgetWords.short(row.name.title),
            spoken: row.hours.spoken,
        )
    }
}
