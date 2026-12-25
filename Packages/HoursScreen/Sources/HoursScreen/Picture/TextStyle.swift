/// How large and how bold a text is.
///
/// Every text has the font of the system with digits of equal width.
public struct TextStyle: Hashable, Sendable {
    /// How bold it is, by the names that the system has for it.
    public enum Weight: Hashable, Sendable {
        case regular
        case medium
        case semibold
        case bold
    }

    /// The size in points.
    public let size: Double
    /// How bold it is.
    public let weight: Weight

    /// The height of a line of it.
    var line: Double { size * Design.Text.line }
    /// From the middle of a line of it to its foot.
    var foot: Double { size * Design.Text.foot }

    /// Returns the style so many times larger, because the device shows larger text.
    func grown(by text: Double) -> Self { Self(size: size * text, weight: weight) }
}
