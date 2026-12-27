import XCUIAutomation

extension XCUICoordinate {
    /// Does what a person does to choose what lies there.
    func choose() { tap() }

    /// Moves a finger from here to another place, and lifts it on the way.
    func flick(to end: XCUICoordinate) {
        press(forDuration: 0, thenDragTo: end, withVelocity: .fast, thenHoldForDuration: 0)
    }
}
