import XCUIAutomation

extension XCUIElement {
    /// The value that VoiceOver speaks, or an empty text when there is none.
    var valueText: String { value as? String ?? "" }
}
