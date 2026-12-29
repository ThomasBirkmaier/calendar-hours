import CoreGraphics
import HoursCore
import HoursScreen

extension HomeMeasures {
    /// The box in which a finger opens or closes a figure.
    struct FigureBox: Identifiable {
        /// What the figure tells of.
        ///
        /// While the settings of a window are open, a click on several figures does the same.
        let id: SpokenHome.Element.Subject
        /// What a tap does.
        let step: Step
        /// Where it lies.
        let box: CGRect
    }

    /// The upper edge of the boxes of the week.
    private static let head = 6.0
    /// How far the boxes of the week reach below the foot of the figure while its days are open.
    ///
    /// The line for the time with the commute comes on top.
    private static let footOfOpen = 15.0
    /// How far they reach below the line of the week when a cause stands there.
    private static let footOfCause = 14.0

    private var footOfOpenWeek: Double {
        heights.figure + Self.footOfOpen * text + heightOfCommute
    }

    /// Returns the box in which VoiceOver finds why figures are absent.
    ///
    /// No figure and no day reaches into it. While the week is open, nothing is seen of the cause,
    /// but it is still spoken between the figures and the first day.
    ///
    /// - Parameters:
    ///   - word: The word that leads to them, as long as it is seen.
    ///   - days: The rows of the days that take a finger.
    /// - Returns: The box.
    func boxOfCause(with word: NotePlace.Word?, above days: [DayPlace]) -> CGRect {
        // Where the days always stand, a cause has its place beside the figures of the week.
        if isWide { return word.map { CGRect($0.box) } ?? .null }
        guard let first = days.first else {
            return box(
                from: columns.left,
                to: columns.right,
                top: heights.line + Self.footOfCause,
                foot: word?.box.bottom ?? heights.month.top,
            )
        }
        return boxOfTimes(above: first)
    }

    /// Returns the box of the times of day above the first day of the opened week.
    func boxOfTimes(above first: DayPlace) -> CGRect {
        box(from: columns.left, to: columns.right, top: footOfOpenWeek, foot: first.box.top)
    }

    /// Returns the boxes that take a finger: those of all figures, and of the days that are seen.
    ///
    /// - Parameters:
    ///   - figures: What the home screen says.
    ///   - days: The rows of the days that take a finger.
    ///   - openDay: The day whose sheet covers some of the others, or nil.
    /// - Returns: The boxes, those of the days at the end.
    func boxes(
        of figures: HomeFigures,
        _ days: [DayPlace],
        _ openDay: OpenDay?,
    ) -> [FigureBox] {
        boxes(of: figures, days.filter { openDay?.hides($0) != true })
    }

    /// Returns the boxes of all figures and of the days of an opened week.
    ///
    /// The boxes of a column touch one another, so no tap falls between two. Without days on site,
    /// each box has the whole width. Where the days of the week always stand, a click on them reads
    /// an event and opens none, so they have no box.
    ///
    /// - Parameters:
    ///   - figures: What the home screen says.
    ///   - days: The rows of the days that take a finger.
    /// - Returns: The boxes, those of the days at the end.
    func boxes(of figures: HomeFigures, _ days: [DayPlace]) -> [FigureBox] {
        if let wide { return wide.boxes(of: figures) }
        let row = { row(figures.hours(of: $0), figures.rate(of: $0), from: $1, to: $2) }
        // The sentences of the settings stand above the line of the week.
        let first = settings.week > 0 ? headOfLines : Self.head
        return row(.week, first, foot(of: figures.week))
            + row(.month, heights.month.top, heights.month.bottom)
            + row(.year, heights.year.top, heights.year.bottom)
            + days.map { FigureBox(id: .day($0.id), step: .day($0.id), box: CGRect($0.box)) }
    }

    /// Returns the lower edge of the boxes of the week.
    private func foot(of week: WeekPage) -> Double {
        if week.hours.isOpen { return footOfOpenWeek }
        if settings.week <= 0, case .cause = week.note { return heights.line + Self.footOfCause }
        return heights.month.top
    }

    /// Returns the box of the hours and the one of the days on site, if there are any.
    private func row(
        _ hours: HoursFigure,
        _ rate: RateFigure?,
        from top: Double,
        to foot: Double,
    ) -> [FigureBox] {
        let end = width - Self.side
        let middle = rate == nil ? end : columns.line
        let first = FigureBox(
            id: .hours(hours.unit),
            step: hours.step,
            box: box(from: Self.side, to: middle, top: top, foot: foot),
        )
        let second = rate.map { rate in
            let box = box(from: first.box.maxX, to: end, top: top, foot: foot)
            return FigureBox(id: .onSite(rate.unit), step: rate.step, box: box)
        }
        return [first, second].compactMap(\.self)
    }
}
