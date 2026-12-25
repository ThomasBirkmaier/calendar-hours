import SwiftUI

/// How far a text has scrolled, and how much of it still lies below its area.
struct ScrollReach: Equatable {
    /// What lies above the area, in points.
    var offset = 0.0
    /// What lies below it.
    var rest = 0.0
}

extension ScrollReach {
    /// Reads both from a scroll view.
    init(_ geometry: ScrollGeometry) {
        offset = geometry.contentOffset.y + geometry.contentInsets.top
        rest = geometry.contentSize.height - geometry.containerSize.height - offset
    }
}
