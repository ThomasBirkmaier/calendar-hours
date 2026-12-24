import Foundation

/// One number of the picture: at rest, held by a finger or on its way to a goal.
///
/// It is a value that changes only when a person or a reading does something, not with each frame.
/// What a frame shows is `state(at:)`.
struct Track: Hashable {
    private struct Way: Hashable {
        let start: Date
        let from: Moving
        let spring: Spring
        /// Kept as a moment, because the frame that is drawn at this very moment is the last one.
        let end: Date
    }

    /// How much earlier than the start of a movement a frame may ask, in seconds.
    private static let lateness = 0.1

    /// Where the number comes to rest, or where it is held.
    private(set) var goal: Double
    private var way: Way?

    /// When the number comes to rest.
    var restsFrom: Date {
        way?.end ?? .distantPast
    }

    /// Creates a number that rests at a value.
    init(at value: Double) {
        goal = value
    }

    /// Returns where the number is at a moment and how fast it goes.
    func state(at moment: Date) -> Moving {
        guard let way, moment < way.end else { return Moving(value: goal) }
        let seconds = moment.timeIntervalSince(way.start)
        // A clock that was set back would otherwise hold the number where it set out.
        guard seconds > -Self.lateness else { return Moving(value: goal) }
        return way.spring.state(of: way.from, to: goal, after: seconds)
    }

    /// Sends the number to a goal from where it is.
    ///
    /// - Parameters:
    ///   - goal: Where it comes to rest.
    ///   - spring: How it gets there.
    ///   - start: The moment at which it sets out.
    ///   - speed: The speed that a finger gives it, or nil when it keeps its own.
    mutating func go(to goal: Double, by spring: Spring, at start: Date, speed: Double?) {
        let now = state(at: start)
        let from = Moving(value: now.value, speed: speed ?? now.speed)
        let end = start + spring.restTime(of: from, to: goal)
        way = Way(start: start, from: from, spring: spring, end: end)
        self.goal = goal
    }

    /// Puts the number under a finger, or where it belongs without a movement.
    mutating func hold(at value: Double) {
        self = Self(at: value)
    }
}
