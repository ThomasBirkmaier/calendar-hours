/// A rectangle of the picture, in points from the upper left corner of the screen.
///
/// The one of Foundation needs another module on a Mac than on Linux, and this package knows
/// neither.
public struct Box: Hashable, Sendable {
    /// Its left edge.
    public let left: Double
    /// Its upper edge.
    public let top: Double
    /// How far it goes to the right.
    public let width: Double
    /// How far it goes down.
    public let height: Double

    /// The middle between its left and its right edge.
    var middle: Double { left + width.half }
    /// Its right edge.
    var right: Double { left + width }
    /// Its lower edge.
    var bottom: Double { top + height }
}
