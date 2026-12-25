import SwiftUI

/// The lengths of the list for large text, in points.
enum ListDesign {
    /// From the edges of the window to the texts.
    static let side = 20.0
    /// The room below the last line, in which the buttons of glass float.
    static let foot = 74.0
    /// The height of the edge at the bottom below which the texts get blurred.
    static let edge = 56.0
    /// The least height of what a finger can touch.
    static let box = 44.0
    /// Above and below a figure.
    static let air = 8.0
    /// Between the texts of a figure, and between a name and what stands beside it.
    static let gap = 4.0
    static let column = 12.0
    /// How much the signs beside the texts grow with them at most.
    private static let largestSign = 1.6
    /// The height of a bar with its marks.
    static let bar = 20.0
    /// How far what is open stands to the right.
    static let inset = 16.0

    /// Returns how much larger the signs beside the texts are than in the picture.
    ///
    /// - Parameter text: How much larger than by default the device shows text.
    /// - Returns: The same, up to a limit from which on the signs would take the room of the words.
    static func signs(beside text: Double) -> Double { min(text, largestSign) }

    /// Returns the style of the system that stands for a size of the picture.
    static func style(for size: Double) -> Font.TextStyle {
        switch size {
        case ...HomeDesign.Size.note: .footnote
        case ...HomeDesign.Size.small: .subheadline
        case ...HomeDesign.Size.name: .body
        default: .title3
        }
    }
}
