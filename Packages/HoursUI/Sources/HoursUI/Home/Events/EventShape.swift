import HoursScreen

/// How the title and the times of an event share their row.
struct EventShape: Equatable {
    /// How many lines the row has.
    let lines: Int
    /// Whether the times have the last line for themselves, because they leave the title too little
    /// room beside them.
    let hasTimesBelow: Bool
    /// The width for the title, in points.
    let title: Double
}

extension EventShape {
    /// Finds out how both share a row.
    ///
    /// - Parameters:
    ///   - event: The event.
    ///   - grid: Where the texts of all events stand.
    ///   - text: How much larger than by default the device shows text.
    ///   - widths: Measures the texts.
    @MainActor
    init(of event: EventText, in grid: EventGrid, text: Double, _ widths: TextWidths) {
        let size = HomeDesign.Size.small * text
        let all = max(grid.space.left + grid.space.width - grid.titles, 0)
        let times = widths.width(of: event.times, size: size, weight: .regular)
        let beside = max(all - times - EventDesign.gap * text, 0)
        let needed = widths.width(of: event.title, size: size, weight: .regular)
        hasTimesBelow = beside < grid.leastTitle && needed > beside
        title = hasTimesBelow ? all : beside
        let titles = widths.lines(of: event.title, size: size, in: title)
        lines = titles + (hasTimesBelow ? 1 : 0)
    }
}
