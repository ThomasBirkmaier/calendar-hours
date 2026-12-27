import XCUIAutomation

extension XCUICoordinate {
    /// Does what a person does to choose what lies there.
    func choose() { click() }

    /// Drags with the pointer from here to another place, and lets go on the way.
    func flick(to end: XCUICoordinate) {
        click(forDuration: 0, thenDragTo: end, withVelocity: .fast, thenHoldForDuration: 0)
    }
}
