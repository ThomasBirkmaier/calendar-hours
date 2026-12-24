/// What the scroll view of the strip reports.
///
/// The scroll view has no content of its own. It turns fingers, trackpads and wheels into an offset
/// in points, with the momentum of the system.
public enum Scroll: Hashable, Sendable {
    /// A person has taken hold of it while it stood at an offset.
    ///
    /// When this ends the momentum, it is reported before the rest.
    case touched(Double)
    /// Its offset has changed, by hand or by momentum.
    case moved(Double)
    /// The finger has left it, and its momentum may move it on.
    ///
    /// It also follows a trackpad or a wheel that takes hold of it, because no finger lies there.
    case lifted
    /// It has come to rest, and no finger is on it any more.
    ///
    /// This follows every touch, even when a step or another finger has taken the strip meanwhile,
    /// because a click may count again only from then on. Reported while a finger still rests on
    /// the strip that it has stopped, it would let this finger leave as a tap.
    case rested
}
