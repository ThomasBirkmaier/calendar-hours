/// What the scroll view of the strip reports.
///
/// The scroll view has no content of its own. It turns fingers, trackpads and wheels into an offset
/// in points, with the momentum of the system.
public enum Scroll: Hashable, Sendable {
    /// A person has taken hold of it while it stood at an offset.
    case touched(Double)
    /// Its offset has changed, by hand or by momentum.
    case moved(Double)
    /// It has come to rest.
    ///
    /// This follows every touch, even when a step or another finger has taken the strip meanwhile,
    /// because a click counts again only from then on.
    case rested
}
