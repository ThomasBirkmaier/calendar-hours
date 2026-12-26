import XCUIAutomation

extension XCUIElement {
    /// The value that VoiceOver speaks, or an empty text when there is none.
    var valueText: String { value as? String ?? "" }
    /// What VoiceOver names before the first colon, such as the week of a figure.
    var periodText: String { String(label.prefix { $0 != ":" }) }

    /// Where its upper edge lies once it has come to rest, in whole points.
    var topAtRest: Int {
        var (last, now) = (Int.min, Int(frame.minY.rounded()))
        while now != last { (last, now) = (now, Int(frame.minY.rounded())) }
        return now
    }
}
