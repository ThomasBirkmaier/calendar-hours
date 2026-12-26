import XCUIAutomation

extension XCUIElement {
    /// The value that VoiceOver speaks, or an empty text when there is none.
    var valueText: String { value as? String ?? "" }
    /// What VoiceOver names before the first colon, such as the week of a figure.
    var periodText: String { String(label.prefix { $0 != ":" }) }

    /// Where its upper edge lies, in whole points.
    var top: Int { Int(frame.minY.rounded()) }

    /// Returns whether its upper edge comes to a height, in whole points.
    func comes(to height: Int) -> Bool {
        wait(for: \.top, toEqual: height, timeout: InventedApp.patience)
    }
}
