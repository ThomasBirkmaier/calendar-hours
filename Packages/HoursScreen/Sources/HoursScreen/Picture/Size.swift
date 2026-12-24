/// The size of the safe area of the screen or of the window, in points.
public struct Size: Hashable, Sendable {
    let width: Double
    let height: Double

    /// Creates the size.
    public init(width: Double, height: Double) {
        self.width = width
        self.height = height
    }
}
