import XCUIAutomation

extension XCUIElement {
    /// Where its upper edge lies, in whole points.
    var top: Int { Int(frame.minY.rounded()) }

    /// Returns whether its upper edge comes to a height, in whole points.
    func comes(to height: Int) -> Bool {
        wait(for: \.top, toEqual: height, timeout: InventedApp.patience)
    }
}
