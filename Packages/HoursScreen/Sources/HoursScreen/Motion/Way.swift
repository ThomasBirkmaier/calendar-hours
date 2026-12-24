import Foundation

/// A way of a number to a goal.
struct Way: Hashable {
    let start: Date
    let goal: Double
    /// Kept as a moment, because the frame that is drawn at this very moment is the last one.
    let end: Date
    private let from: Moving
    private let spring: Spring

    /// Creates the way that a spring makes from a state on.
    init(from state: Moving, to goal: Double, by spring: Spring, at start: Date) {
        self.start = start
        self.goal = goal
        self.spring = spring
        from = state
        end = start + spring.restTime(of: state, to: goal)
    }

    /// Returns where the number is at a moment and how fast it goes.
    func state(at moment: Date) -> Moving {
        guard moment < end else { return Moving(value: goal) }
        return spring.state(of: from, to: goal, after: moment.timeIntervalSince(start))
    }

    /// Returns when the number has come within a distance of the goal.
    func arrival(within distance: Double) -> Date {
        start + spring.time(of: from, to: goal, within: distance)
    }
}
