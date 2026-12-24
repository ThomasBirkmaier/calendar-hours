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
}
