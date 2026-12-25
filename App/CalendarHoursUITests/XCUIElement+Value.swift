import XCUIAutomation

extension XCUIElement {
    /// The value that VoiceOver speaks, or an empty text when there is none.
    var valueText: String { value as? String ?? "" }
    /// What VoiceOver names before the first colon, such as the week of a figure.
    var periodText: String { String(label.prefix { $0 != ":" }) }
}
