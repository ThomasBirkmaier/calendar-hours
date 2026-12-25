import Observation

/// Knows how far a text has scrolled.
///
/// Only the fade at the edges of the text reads it while the text is drawn. So nothing else is
/// worked out anew in each frame of a scroll.
@MainActor
@Observable
final class ScrollWatch {
    /// What lies above and below the area.
    var reach = ScrollReach()

    deinit {
        // Nothing has to be given back.
    }
}
