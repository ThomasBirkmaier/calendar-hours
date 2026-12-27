import XCUIAutomation

extension XCUIElement {
    /// The value that VoiceOver speaks, or an empty text when there is none.
    var valueText: String { value as? String ?? "" }
    /// What VoiceOver names before the first colon, such as the week of a figure.
    var periodText: String { Self.period(of: label) }
    /// The same of a value, such as that of the strip, which tells its hours as well on a Mac.
    var periodOnShow: String { Self.period(of: valueText) }

    /// Where its upper edge lies, in whole points.
    var top: Int { Int(frame.minY.rounded()) }

    private static func period(of words: String) -> String { String(words.prefix { $0 != ":" }) }

    /// Returns whether its upper edge comes to a height, in whole points.
    func comes(to height: Int) -> Bool {
        wait(for: \.top, toEqual: height, timeout: InventedApp.patience)
    }
}
