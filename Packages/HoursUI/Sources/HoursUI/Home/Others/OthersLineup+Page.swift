import HoursScreen

extension OthersLineup {
    /// Finds the calendars of the page to which the person has turned, or nil when there are none.
    ///
    /// - Parameters:
    ///   - known: The calendars.
    ///   - places: The places on a sheet, or none on a page, where they stand in one line.
    ///   - space: The width of this line.
    ///   - widths: Measures the texts.
    @MainActor
    init?(
        pageOf known: OtherCalendars,
        on places: [Box],
        in space: Double,
        _ widths: TextWidths,
    ) {
        let page =
            places.isEmpty
            ? known.page { OthersRow.width(of: $0, among: known, text: 1, widths) <= space }
            : known.grid
        guard let page else { return nil }
        self.init(line: page, hasPeriod: true, work: nil, room: nil, isPaged: true)
    }
}
