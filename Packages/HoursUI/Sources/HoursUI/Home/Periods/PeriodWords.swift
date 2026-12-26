import HoursScreen

/// The texts of a month or a year in the forms for which its row has room.
struct PeriodWords: Equatable {
    /// The name.
    let name: String
    /// The part of their size in which the hours and their target are drawn.
    let part: Double
    /// The days that a month still needs, or nil when it needs none.
    let remaining: String?

    /// Finds the forms.
    ///
    /// - Parameters:
    ///   - row: What the row says.
    ///   - onSite: Its days on site, or nil when there is no column for them.
    ///   - place: Where it stands.
    ///   - widths: Measures the texts.
    @MainActor
    init(
        of row: PeriodRow,
        _ onSite: OnSiteFigures?,
        in place: PeriodPlace,
        _ widths: TextWidths,
    ) {
        let space = place.space
        let hours =
            space.choosesForms ? Self.width(of: row.hours, in: place.heights, widths) : 0
        part = space.size(ofHours: hours, behind: row, width: widths.width(of:in:))
        name = space.title(of: row, before: hours * part, width: widths.width(of:in:))
        remaining = onSite?.remaining.map { space.text(of: $0, width: widths.width(of:in:)) }
    }

    /// Returns the width of some hours with their target in their whole size.
    @MainActor
    private static func width(
        of hours: HoursFigure,
        in heights: RowHeights,
        _ widths: TextWidths,
    ) -> Double {
        let target = hours.behindActual.map { " " + $0 } ?? ""
        return widths.width(of: hours.text ?? "", size: heights.figureSize, weight: .semibold)
            + widths.width(of: target, size: heights.targetSize, weight: .regular)
    }
}
