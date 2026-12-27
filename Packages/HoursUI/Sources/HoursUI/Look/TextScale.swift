/// How the app learns how much larger than by default the person wants text to be.
///
/// The system rounds a scaled length to whole pixels. A length of 1 would stay 1 at the first size
/// above the default and be 1.33 at the second, so a long one is scaled.
enum TextScale {
    /// The length to scale, by which the scaled one is then divided.
    static let length = 1_000.0
}
