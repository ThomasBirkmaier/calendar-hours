import SwiftUI

/// A bar that is open around a mark that stands on it.
///
/// The gap is cut out. Painted, it would be a block when the system tints the widget.
struct OpenBar: Shape {
    /// The whole bar.
    let bar: Bar
    /// What is cut out of it, or nil without a mark.
    let gap: UprightMark?

    func path(in rect: CGRect) -> Path {
        let whole = bar.path(in: rect)
        // Cut out of nothing, the gap itself would be left.
        guard let gap, !whole.isEmpty else { return whole }
        return whole.subtracting(gap.path(in: rect))
    }
}
