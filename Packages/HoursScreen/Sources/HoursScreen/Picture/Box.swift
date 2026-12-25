/// A rectangle of the picture, in points from the upper left corner of the safe area.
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
    public var right: Double { left + width }
    /// Its lower edge.
    public var bottom: Double { top + height }

    /// Returns whether a spot lies in it or on its edge.
    func contains(_ spot: Spot) -> Bool {
        (left...right).contains(spot.left) && (top...bottom).contains(spot.top)
    }

    /// Returns the box with more space on both sides and at both ends.
    func grown(by side: Double, atEnds end: Double) -> Self {
        Self(
            left: left - side,
            top: top - end,
            width: width + side + side,
            height: height + end + end,
        )
    }
}
