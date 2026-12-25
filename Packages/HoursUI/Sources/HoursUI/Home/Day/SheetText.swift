import HoursScreen

/// A text on the sheet of a day: an event with its times, or what is said about the day before
/// its events.
struct SheetText: Equatable, Identifiable {
    /// Its place among the events, or -1 for what stands before them.
    let id: Int
    /// The title of the event, or the words.
    let title: String
    /// The word that marks a commute, or nil.
    let kind: String?
    /// The times, or nil for the words.
    let times: String?
}

extension SheetText {
    /// Returns what the sheet says about a day, from the top down.
    static func all(of page: DayPage) -> [Self] {
        let words = [page.dayOff?.title ?? page.noEvents].compactMap(\.self)
            .map { Self(id: -1, title: $0, kind: nil, times: nil) }
        return words
            + (page.events.content ?? [])
            .map { Self(id: $0.id, title: $0.title, kind: $0.kind, times: $0.times) }
    }

    /// Returns the parts of its title.
    ///
    /// - Parameters:
    ///   - size: The size of the text, in points.
    ///   - gap: How far the kind stands behind the title, in points.
    ///   - widths: Measures the texts.
    /// - Returns: The parts in their order.
    @MainActor
    func runs(size: Double, gap: Double, _ widths: TextWidths) -> [TextRun] {
        let first = TextRun(text: title, weight: times == nil ? .regular : .medium, kern: 0)
        guard let kind else { return [first] }
        let space = widths.width(of: " ", size: size, weight: .regular)
        return [
            first, TextRun(text: " ", weight: .regular, kern: gap - space),
            TextRun(text: kind, weight: .regular, kern: 0),
        ]
    }
}
