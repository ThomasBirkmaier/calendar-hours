import HoursScreen

extension OpenEvents {
    /// Returns how the name, the day and the hours of a title share their row.
    @MainActor
    func shape(of title: TitleRow, text: Double, _ widths: TextWidths) -> TitleShape {
        TitleShape(of: title, beside: page.widestHours, in: grid, text: text, widths)
    }
}
