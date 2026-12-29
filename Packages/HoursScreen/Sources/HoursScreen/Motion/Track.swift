import Foundation

/// One number of the picture: at rest, held by a finger or on its way to a goal.
///
/// It is a value that changes only when a person or a reading does something, not with each frame.
/// What a frame shows is `state(at:)`.
struct Track: Hashable {
    /// How much earlier than the start of a movement a frame may ask, in seconds.
    static let lateness = 0.1

    /// Where the number comes to rest after its last way, or where it is held.
    private(set) var goal: Double
    /// The present way and the one that is planned after it, if there are any.
    private var ways: [Way] = []

    /// Creates a number that rests at a value.
    init(at value: Double) {
        goal = value
    }

    /// Returns where the number is at a moment and how fast it goes.
    func state(at moment: Date) -> Moving {
        way(at: moment)?.state(at: moment) ?? Moving(value: goal)
    }

    /// Returns when the number comes to rest, or the distant past when it rests at a moment and no
    /// later way is planned.
    func restsFrom(at moment: Date) -> Date {
        guard way(at: moment) != nil, let end = ways.last?.end, moment < end else {
            return .distantPast
        }
        return end
    }

    /// Returns when the number has come within a distance of the goal of its present way, which is
    /// the moment itself when it already is there.
    func arrival(within distance: Double, at moment: Date) -> Date {
        max(way(at: moment)?.arrival(within: distance) ?? moment, moment)
    }

    /// Sends the number to a goal from where it is, and forgets what was planned.
    ///
    /// - Parameters:
    ///   - goal: Where it comes to rest.
    ///   - spring: How it gets there.
    ///   - start: The moment at which it sets out.
    ///   - speed: The speed that a finger gives it, or nil when it keeps its own.
    mutating func go(to goal: Double, by spring: Spring, at start: Date, speed: Double?) {
        let now = state(at: start)
        let from = Moving(value: now.value, speed: speed ?? now.speed)
        ways = [Way(from: from, to: goal, by: spring, at: start)]
        self.goal = goal
    }

    /// Plans a way that begins later, in place of any other plan.
    ///
    /// - Parameters:
    ///   - goal: Where the number comes to rest.
    ///   - spring: How it gets there.
    ///   - start: The moment at which it sets out, from where it then is.
    ///   - now: The present moment.
    mutating func plan(_ goal: Double, by spring: Spring, at start: Date, after now: Date) {
        forgetPlan(at: now)
        // A way that has long ended would be seen again after a clock that is set back.
        if ways.first.map({ $0.end <= now }) ?? true {
            ways = [Way(from: Moving(value: self.goal), to: self.goal, by: spring, at: now)]
        }
        ways.append(Way(from: state(at: start), to: goal, by: spring, at: start))
        self.goal = goal
    }

    /// Forgets a way that has not begun yet.
    mutating func forgetPlan(at moment: Date) {
        ways = way(at: moment).map { [$0] } ?? []
        goal = ways.first?.goal ?? goal
    }

    /// Puts the number under a finger, or where it belongs without a movement.
    mutating func hold(at value: Double) {
        self = Self(at: value)
    }

    /// Returns the way that the number is on at a moment or has come to its end, or nil when it has
    /// not moved.
    ///
    /// A clock that was set back would otherwise hold the number where it set out, until the clock
    /// has come to the same time again.
    private func way(at moment: Date) -> Way? {
        guard let first = ways.first, moment > first.start - Self.lateness else { return nil }
        return ways.last { $0.start <= moment } ?? first
    }
}
