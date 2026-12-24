/// The numbers of the design, each one once: lengths in points, times in seconds.
///
/// A range gives the value on a small and on a large screen; screens between them lie between.
enum Design {}

extension ClosedRange<Double> {
    /// Returns the value that lies a part of the way between the bounds.
    func value(at part: Double) -> Double {
        lowerBound.mixed(with: upperBound, part)
    }
}
