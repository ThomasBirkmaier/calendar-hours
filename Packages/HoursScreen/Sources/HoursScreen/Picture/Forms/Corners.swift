/// How round the corners of a block are, as the radius of each in points.
public struct Corners: Hashable, Sendable {
    /// The two at the top.
    public let upper: Double
    /// The two at the foot, which are square where a column stands on its line.
    public let lower: Double
}
