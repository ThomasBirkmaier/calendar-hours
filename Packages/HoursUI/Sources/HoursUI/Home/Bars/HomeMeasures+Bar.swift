import CoreGraphics

extension HomeMeasures {
    /// The height of the box of a bar, which has room for the marks across it.
    private static let bar = 16.0

    /// Returns the box of a bar whose middle lies at a height.
    func bar(at middle: Double, from left: Double, to right: Double) -> CGRect {
        CGRect(
            x: left,
            y: grid.edge(near: middle) - Self.bar.half,
            width: max(right - left, 0),
            height: Self.bar,
        )
    }
}
