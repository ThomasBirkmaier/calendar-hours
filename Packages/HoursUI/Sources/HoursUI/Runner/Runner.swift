import SwiftUI

/// The body of glass over the strip, which frames the week that is read.
struct Runner: Hashable {
    /// Where it lies.
    let box: CGRect
    /// The radius of its corners.
    let radius: Double
    /// How wide its edge is, in which the glass bends what lies below.
    let rim: Double
    /// The line on which the weeks stand.
    let base: Double

    /// Its outline, the same that the glass of the system has.
    var shape: Path { Path(roundedRect: box, cornerRadius: radius, style: .continuous) }
}
