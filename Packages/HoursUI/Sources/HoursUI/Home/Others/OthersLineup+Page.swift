import HoursScreen

extension OthersLineup {
    /// Finds the calendars of the page to which the person has turned, or nil when there are none.
    ///
    /// - Parameters:
    ///   - known: The calendars.
    ///   - dots: The room for the dot before each name.
    ///   - places: The places on a sheet, or none on a page, where they stand in one line.
    ///   - space: The width of this line.
    ///   - widths: Measures the texts.
    @MainActor
    init?(
        pageOf known: OtherCalendars,
        with dots: CalendarCell.Space,
        on places: [Box],
        in space: Double,
        _ widths: TextWidths,
    ) {
        let fits = { (line: OtherCalendars.Line) in
            let texts = OthersRow.width(of: line, among: known, text: 1, widths)
            return texts + Double(line.figures.count) * dots.name <= space
        }
        let page = places.isEmpty ? known.page(where: fits) : known.grid
        guard let page else { return nil }
        self.init(
            line: page,
            only: nil,
            hasPeriod: true,
            room: nil,
            hasChoice: false,
            dots: dots,
        )
    }
}
