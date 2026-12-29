import Foundation

@testable import HoursScreen

/// A scroll view as the system runs it: it follows the finger, asks where to land, slows down and
/// goes back to the middle at rest.
struct FakeScrollView {
    static let middle = 50_000.0
    /// The part of the speed, in seconds, that a scroll view runs on with its usual slowing down.
    private static let reach = 0.499

    var offset = Self.middle
    var moment = start
    /// Where the finger comes down, or nil for a trackpad.
    var finger: Spot?

    /// Puts the finger down, moves it, lifts it with a speed and waits for the strip to rest.
    ///
    /// - Returns: The places of the strip in each frame.
    mutating func flick(
        _ screen: inout Screen,
        by way: Double,
        speed: Double,
        until end: Double = 9,
    ) -> [Double] {
        screen.scroll(.touched(offset, finger: finger), at: moment)
        for _ in 0..<12 { move(&screen, to: offset + way / 12) }
        let goal = screen.landing(near: offset + speed * Self.reach, at: moment)
        var places: [Double] = []
        let lifted = moment
        screen.scroll(.lifted, at: moment)
        while abs(goal - offset) > 0.1, moment < lifted + end {
            move(&screen, to: goal + (offset - goal) * exp(-frame / 0.325))
            places.append(screen.pose(at: moment).week)
        }
        guard moment < lifted + end else { return places }
        move(&screen, to: goal)
        screen.scroll(.rested, at: moment)
        offset = Self.middle
        screen.scroll(.moved(offset), at: moment)
        return places + [screen.pose(at: moment).week]
    }

    private mutating func move(_ screen: inout Screen, to next: Double) {
        moment += frame
        offset = next
        screen.scroll(.moved(offset), at: moment)
    }
}
