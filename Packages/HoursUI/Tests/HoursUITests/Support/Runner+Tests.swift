import CoreGraphics

@testable import HoursUI

extension Runner {
    /// A runner in the middle of a drawing, with a rim that is wide enough to look into.
    static let wide = Self(
        box: CGRect(x: 20, y: 10, width: 60, height: 80),
        radius: 8,
        rim: 20,
        base: 80,
    )
}
