public import Foundation

/// What a pointer reads on the strip, and what it has just left.
///
/// A window keeps it beside its `Screen`, because a pointer moves nothing there. It asks
/// `Screen.pointed` anew when the pointer or anything on the screen has moved, and hands the answer
/// over, or nil when the window lies behind another one.
public struct PointerReading: Hashable, Sendable {
    /// What is seen of it at one moment.
    struct Seen {
        /// What the label tells of, also while it goes.
        var last: Pointed?
        /// How far each week and each day has its full tone, from 0 to 1.
        var parts: [Pointed: Double] = [:]

        /// How much of the label is seen, from 0 to 1.
        ///
        /// All ways are equally long. So on the way from one week to another the parts of both are
        /// together 1, and the label stays.
        var label: Double { parts.values.reduce(0, +).clamped(to: 0...1) }
    }

    /// How long all that a pointer brings takes to come and to go, in seconds.
    public static let fades = Design.Pointer.fades
    private static let spring = Spring(duration: fades, bounce: 0)

    private var last: Pointed?
    private var tracks: [Pointed: Track] = [:]

    /// Creates the reading of a pointer that has read nothing yet.
    public init() {}

    /// Reads a week or a day, or nothing any more.
    ///
    /// The label goes to it at once, and the tone of what was read before fades.
    public mutating func read(_ next: Pointed?, at moment: Date) {
        guard tracks.first(where: { $0.value.goal == 1 })?.key != next else { return }
        // Those that have gone are not needed any more.
        tracks = tracks.filter { $0.value.state(at: moment).value > 0 }
        if let next {
            tracks[next] = tracks[next] ?? Track(at: 0)
            last = next
        }
        for read in tracks.keys {
            tracks[read]?.go(to: read == next ? 1 : 0, by: Self.spring, at: moment, speed: nil)
        }
    }

    /// Returns when all of it has come or gone, or the distant past when nothing changes at a
    /// moment.
    public func restsFrom(at moment: Date) -> Date {
        tracks.values.map { $0.restsFrom(at: moment) }.reduce(.distantPast, max)
    }

    /// Returns what is seen at a moment.
    func seen(at moment: Date) -> Seen {
        let parts = tracks.mapValues { $0.state(at: moment).value }
        return Seen(last: last, parts: parts.filter { $0.value > 0 })
    }
}
