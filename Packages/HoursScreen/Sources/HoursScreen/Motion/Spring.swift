import Foundation

/// How a number comes to rest at a goal.
///
/// The way is a formula of the time and not a sum of small steps. So a frame that is late or left
/// out changes nothing, and the number can be asked for at any moment.
struct Spring: Hashable {
    /// What is too small to be seen, in weeks or in parts of a way.
    private static let nothing = 0.0005
    /// A whole turn, as an angle.
    private static let turn = Double.pi + Double.pi
    /// After so many rounds the time to rest changes no more.
    private static let rounds = 8

    /// The turns that the spring would make without friction, as an angle for each second.
    private let pace: Double
    /// The friction: 1 for a spring that never passes its goal from rest, less for one that does.
    private let friction: Double

    /// How fast the spring swings to and fro, or 0 when it does not swing.
    private var swing: Double { pace * (1 - friction * friction).squareRoot() }

    /// Creates a spring from the two values by which SwiftUI describes one.
    ///
    /// - Parameters:
    ///   - duration: About how long the way takes.
    ///   - bounce: From 0 for a spring that does not swing up to, but not including, 1.
    init(duration: TimeInterval, bounce: Double) {
        pace = Self.turn / duration
        friction = 1 - bounce
    }

    /// Creates a spring that forgets a number evenly.
    ///
    /// - Parameter memory: The time after which a third of it is left, when it is let go with the
    ///   speed that takes it to nothing in this time.
    init(memory: TimeInterval) {
        pace = 1 / memory
        friction = 1
    }

    /// Returns the number some seconds after it was let go.
    func state(of start: Moving, to goal: Double, after seconds: TimeInterval) -> Moving {
        guard seconds > 0 else { return start }
        let away = start.value - goal
        let slope = start.speed + friction * pace * away
        let fade = exp(-friction * pace * seconds)
        let (cosine, sine) =
            swing > 0 ? (cos(swing * seconds), sin(swing * seconds) / swing) : (1, seconds)
        let left = fade * (away * cosine + slope * sine)
        let turning = slope * cosine - away * swing * swing * sine
        return Moving(value: goal + left, speed: fade * turning - friction * pace * left)
    }

    /// Returns the time after which nobody can see the number move any more.
    func restTime(of start: Moving, to goal: Double) -> TimeInterval {
        time(of: start, to: goal, within: Self.nothing)
    }

    /// Returns the time after which the number stays within a distance of the goal.
    ///
    /// The formula has no solution for the time, so each round takes the time of the last one to
    /// tell how far the number can still be away.
    func time(of start: Moving, to goal: Double, within distance: Double) -> TimeInterval {
        let away = abs(start.value - goal)
        let slope = abs(start.speed + friction * pace * (start.value - goal))
        let fading = friction * pace
        return (0..<Self.rounds)
            .reduce(1 / fading) { seconds, _ in
                let reach = away + slope * (swing > 0 ? 1 / swing : seconds)
                return log(max(reach, distance) / distance) / fading
            }
    }
}
