import HoursScreen

/// How the name, the day and the hours of a title share their row.
struct TitleShape: Equatable {
    /// Where the name ends at the latest.
    let name: Double
    /// Where the day ends.
    let day: Double
    /// How many lines the name has.
    let lines: Int
}

extension TitleShape {
    /// Finds out how they share a row.
    ///
    /// The room for the day, or else for the sign that closes the title, always stays free. So the
    /// name has the same lines whether the title is open or not.
    ///
    /// - Parameters:
    ///   - title: The title.
    ///   - widest: Hours as wide as those of most titles.
    ///   - grid: Where the texts of all rows stand.
    ///   - text: How much larger than by default the device shows text.
    ///   - widths: Measures the texts.
    @MainActor
    init(
        of title: TitleRow,
        beside widest: String,
        in grid: EventGrid,
        text: Double,
        _ widths: TextWidths,
    ) {
        let (right, size) = (grid.space.right, HomeDesign.Size.small * text)
        let width = { widths.width(of: $0, size: size, weight: $1) }
        let hours = width(title.hours, .semibold)
        let endOfDay = right - max(hours, width(widest, .semibold)) - EventDesign.gap
        let beforeDay = title.dayWhileClosed
            .map { endOfDay - width($0, .regular) - EventDesign.gap }
        let space = (beforeDay ?? right - hours - EventDesign.sign) - grid.space.left
        lines = widths.lines(of: title.name, size: size, in: max(space, 0))
        (name, day) = (grid.space.left + max(space, 0), endOfDay)
    }
}
