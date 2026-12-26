import XCUIAutomation

extension InventedApp {
    /// A figure above the strip, by the name that its element has.
    enum Figure: String, CaseIterable {
        case hoursOfWeek = "hours of the week"
        case hoursOfMonth = "hours of the month"
        case hoursOfYear = "hours of the year"
        case attendanceOfWeek = "days on site of the week"
        case attendanceOfMonth = "days on site of the month"
        case attendanceOfYear = "days on site of the year"
    }

    private static let middle = 0.5

    /// Whether all figures are there and none of them stands there twice.
    ///
    /// The texts that can be seen are silent. XCTest finds them all the same, but without a name.
    var hasEachFigureOnce: Bool {
        Figure.allCases.allSatisfy { figure in
            app.descendants(matching: .any).matching(identifier: figure.rawValue).count == 1
        }
    }

    /// Returns the element that speaks a figure.
    func figure(_ figure: Figure) -> XCUIElement {
        app.descendants(matching: .any)[figure.rawValue]
    }

    /// Returns whether the screen comes to give the figures of a week with this name.
    func shows(week: String) -> Bool { shows(week, in: .hoursOfWeek) }

    /// Returns whether the screen comes to give the figures of this year.
    func shows(year: String) -> Bool { shows(year, in: .hoursOfYear) }

    /// Returns whether a figure comes to be open.
    func isOpen(_ figure: Figure) -> Bool { speaks("Open", for: figure) }

    /// Returns whether all figures that can be opened come to be closed.
    func isClosed() -> Bool {
        Figure.allCases.filter { !Self.isAlwaysOpen($0) }.allSatisfy { speaks("Closed", for: $0) }
    }

    /// Returns whether a figure comes to be spoken with this sentence.
    func says(_ sentence: String, for figure: Figure) -> Bool {
        self.figure(figure).wait(for: \.label, toEqual: sentence, timeout: Self.patience)
    }

    /// Taps or clicks where a figure stands.
    func tap(_ figure: Figure) {
        // The element only speaks, and what lies below it is meant.
        let place = CGVector(dx: Self.middle, dy: Self.middle)
        self.figure(figure).coordinate(withNormalizedOffset: place).choose()
    }

    private func shows(_ period: String, in figure: Figure) -> Bool {
        self.figure(figure).wait(for: \.periodText, toEqual: period, timeout: Self.patience)
    }

    private func speaks(_ value: String, for figure: Figure) -> Bool {
        self.figure(figure).wait(for: \.valueText, toEqual: value, timeout: Self.patience)
    }
}
