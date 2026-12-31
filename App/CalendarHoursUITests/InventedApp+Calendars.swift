import XCUIAutomation

extension InventedApp {
    private static let middle = 0.5

    /// Opens the list of the calendars and in it the titles of one of them or of the work.
    ///
    /// - Parameters:
    ///   - name: The name of the calendar, or the word for the work.
    ///   - period: The month or the year on show, as it is spoken.
    /// - Returns: Whether both have been there.
    func openTitles(of name: String, in period: String) -> Bool {
        // All of the line is one button, which says how many calendars have no room in it.
        let line = button(where: "label CONTAINS %@", "more calendar")
        guard line.waitForExistence(timeout: Self.patience) else { return false }
        chooseBelow(line)
        let entry = button(where: "label BEGINSWITH %@", "\(name), \(period): ")
        // The line that only names it has gone once the list can be closed.
        guard offers("Close the list"), entry.exists else { return false }
        chooseBelow(entry)
        return offers("Close the titles")
    }

    /// Closes the titles that are open, and the list with them.
    func closeTitles() { chooseBelow(app.buttons["Close the titles"]) }

    private func button(where format: String, _ words: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: format, words)).firstMatch
    }

    /// Taps or clicks where an element stands that only speaks for what lies below it.
    private func chooseBelow(_ element: XCUIElement) {
        element.coordinate(withNormalizedOffset: CGVector(dx: Self.middle, dy: Self.middle))
            .choose()
    }
}
