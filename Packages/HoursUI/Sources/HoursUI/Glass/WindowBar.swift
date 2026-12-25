import HoursScreen
import Observation

/// What the bar of a window tells of the figures that the window shows.
@MainActor
@Observable
final class WindowBar {
    /// The figures on show, or nil while there are none.
    var figures: HomeFigures?

    deinit {
        // Nothing has to be given back.
    }
}
