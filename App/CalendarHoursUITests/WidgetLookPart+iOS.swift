import XCUIAutomation

/// Scratch: something on the Home Screen, with what VoiceOver speaks there.
struct WidgetLookPart {
    /// What it speaks, or an empty text.
    let label: String
    /// Where it lies on the screen, in points.
    let frame: CGRect
    /// Whether it is a button.
    let isButton: Bool

    /// Whether it speaks of a week, in the large widget or in another one.
    var isWeek: Bool { label.hasPrefix("Week ") || label.hasPrefix("This week, ") }

    /// Takes over what a look at the screen has found.
    @MainActor
    init(_ snapshot: any XCUIElementSnapshot) {
        label = snapshot.label
        frame = snapshot.frame
        isButton = snapshot.elementType == .button
    }
}
