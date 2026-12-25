import CoreGraphics

extension CGRect {
    /// Returns boxes of the same width side by side that fill this one.
    func columns(_ count: Int) -> [Self] {
        let width = self.width / Double(max(count, 1))
        return (0..<count)
            .map { Self(x: minX + Double($0) * width, y: minY, width: width, height: height) }
    }
}
