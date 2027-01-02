/// What the scroll view of the strip reports.
///
/// The scroll view has no content of its own. It turns fingers, trackpads and wheels into an offset
/// in points, with the momentum of the system.
public enum Scroll: Hashable, Sendable {
    /// A person has taken hold of it while it stood at an offset, with a finger at a spot of the
    /// screen or from afar.
    ///
    /// The pressed button of a mouse is such a finger, so a click begins with a touch as a tap
    /// does. When a touch ends the momentum, it is reported before the rest.
    case touched(Double, finger: Spot? = nil)
    /// Its offset has changed, by hand or by momentum.
    case moved(Double)
    /// The finger has left it, and its momentum may move it on.
    ///
    /// It also follows a trackpad or a wheel that takes hold of it, because no finger lies there.
    case lifted
    /// A hand has let go of it with a speed, in points in a second, and no momentum moves it on.
    ///
    /// This is so on a Mac, where the strip finds its own way to its rest. The report of the rest
    /// follows at once.
    case thrown(speed: Double)
    /// It has come to rest, and no finger is on it any more.
    ///
    /// This follows every touch, even when a step or another finger has taken the strip meanwhile.
    /// Reported while a finger still rests on the strip that it has stopped, it would let this
    /// finger leave as a tap.
    case rested

    /// Where a finger has come down on the strip, or nil when none has.
    var finger: Spot? {
        if case .touched(_, let finger) = self { finger } else { nil }
    }
}
