import HoursScreen

/// How many lines the rows have that are seen when the list opens.
struct EventsPlan {
    /// How many lines the rows have, from the first one on and as far as they can be seen.
    let counts: [Int]
    /// How many lines the name above the list has, or 0 when it stands in the line.
    let name: Int
}

extension EventsPlan {
    /// Makes the plan for the titles that are open.
    ///
    /// - Parameters:
    ///   - events: The titles.
    ///   - text: How much larger than by default the device shows text.
    ///   - widths: Measures the texts.
    @MainActor
    init(for events: OpenEvents, text: Double, _ widths: TextWidths) {
        let grid = events.grid
        name =
            events.name.map { name in
                widths.lines(of: name, size: HomeDesign.Size.small * text, in: grid.space.width)
            } ?? 0
        let room = grid.space.height - (grid.list(of: [], below: name).top - grid.space.top)
        // The words for no events have a row as well.
        var counts = events.page.noEvents == nil ? [] : [1]
        for title in events.page.titles.content ?? [] {
            guard grid.height(of: counts) <= room else { break }
            counts.append(events.shape(of: title, text: text, widths).lines)
            if title.isOpen { counts += Array(repeating: 1, count: title.count) }
        }
        self.counts = counts
    }
}
