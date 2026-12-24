/// A point of the picture, in points from the upper left corner of the safe area.
public struct Spot: Hashable, Sendable {
    /// How far it lies from the left edge.
    public let left: Double
    /// How far it lies from the upper edge.
    public let top: Double

    /// Creates the point.
    public init(left: Double, top: Double) {
        self.left = left
        self.top = top
    }
}
