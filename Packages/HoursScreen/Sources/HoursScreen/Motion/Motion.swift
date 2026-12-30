import Foundation
import HoursCore

/// The ways of everything in a pose.
struct Motion: Hashable {
    /// One track for each part of a pose, in the order of the parts.
    private var tracks: [Track]
    /// The ways of the calendars on the strip.
    private var calendars: CalendarMotion

    /// Creates the motion that rests in a pose.
    init(at pose: Pose) {
        tracks = Pose.Part.allCases.map { Track(at: pose[$0]) }
        calendars = CalendarMotion(at: pose.calendars)
    }

    /// Returns the pose at a moment.
    func pose(at moment: Date) -> Pose {
        var pose = Pose.Part.allCases.reduce(into: Pose()) { pose, part in
            pose[part] = self[part].state(at: moment).value
        }
        if pose.calendar > 0 { pose.calendars = calendars.mix(at: moment) }
        if pose.hasNoMonth { pose.passing = 0 }
        if pose.isAtEndOfZooms { pose.evenness = 0 }
        return pose
    }

    /// Returns when everything comes to rest, or the distant past when it rests at a moment.
    func restsFrom(at moment: Date) -> Date {
        tracks.map { $0.restsFrom(at: moment) }
            .reduce(calendars.restsFrom(at: moment), max)
    }

    /// Returns how much one of the numbers changes in a second.
    func speed(of part: Pose.Part, at moment: Date) -> Double {
        self[part].state(at: moment).speed
    }

    /// Returns where one of the numbers comes to rest, or where it is held.
    func goal(of part: Pose.Part) -> Double { self[part].goal }

    /// Sends a number to where it belongs, or puts it there at once.
    ///
    /// A number that is there or on its way there is left alone.
    mutating func go(_ part: Pose.Part, to goal: Double, at start: Date, atOnce isAtOnce: Bool) {
        guard self[part].goal != goal else { return }
        if isAtOnce {
            hold(part, at: goal)
        } else {
            release(part, to: goal, speed: nil, at: start)
        }
    }

    /// Lets one of the numbers go with the speed of the finger, or with its own.
    ///
    /// The way of the week decides how long all numbers take that say where in time the strip is.
    /// So the week sets out first, as it does in the order of the parts.
    mutating func release(_ part: Pose.Part, to goal: Double, speed: Double?, at start: Date) {
        let week = part == .week ? goal : self[.week].goal
        let weeks = abs(week - self[.week].state(at: start).value)
        self[part].go(to: goal, by: .moving(part, over: weeks), at: start, speed: speed)
    }

    /// Sends the strip on to another year, which comes from the side.
    ///
    /// A year fills the strip, so its way takes no longer than that to the next week.
    ///
    /// - Parameters:
    ///   - goal: Where it comes to rest.
    ///   - speed: The speed that a hand gives the year, or nil when everything keeps its own.
    ///   - start: The moment at which it sets out.
    mutating func turn(to goal: Pose, speed: Double?, at start: Date) {
        for part in Pose.Part.time {
            let push = Pose.Part.year.contains(part) ? speed : nil
            self[part].go(to: goal[part], by: .moving(part, over: 1), at: start, speed: push)
        }
    }

    /// Lets some of the numbers glide to where they belong: fast at first, then ever slower.
    ///
    /// All of them lose the same part of their way in the same time, so they stay together. One
    /// that is there or on its way there is left alone.
    ///
    /// - Parameters:
    ///   - parts: The numbers.
    ///   - goal: Where they come to rest.
    ///   - memory: The time after which a third of the way is left.
    ///   - start: The moment at which they set out.
    mutating func glide(
        _ parts: [Pose.Part],
        to goal: Pose,
        memory: TimeInterval,
        at start: Date,
    ) {
        for part in parts where self[part].goal != goal[part] {
            let left = goal[part] - self[part].state(at: start).value
            let spring = Spring(memory: memory)
            self[part].go(to: goal[part], by: spring, at: start, speed: left / memory)
        }
    }

    /// Sends one of the numbers off with a spring of its own.
    mutating func send(_ part: Pose.Part, to goal: Double, by spring: Spring, at start: Date) {
        self[part].go(to: goal, by: spring, at: start, speed: nil)
    }

    /// Plans a way of one of the numbers that begins later, in place of any other plan.
    mutating func plan(
        _ part: Pose.Part,
        to goal: Double,
        by spring: Spring,
        at start: Date,
        after now: Date,
    ) {
        self[part].plan(goal, by: spring, at: start, after: now)
    }

    /// Lets a number go on the way of another one, from where that one is.
    mutating func pass(_ part: Pose.Part, to other: Pose.Part) {
        self[other] = self[part]
    }

    /// Forgets the ways of some numbers that have not begun yet.
    mutating func forgetPlans(of parts: [Pose.Part], at moment: Date) {
        for part in parts { self[part].forgetPlan(at: moment) }
    }

    /// Returns when one of the numbers has come within a distance of where it goes now.
    func arrival(of part: Pose.Part, within distance: Double, at moment: Date) -> Date {
        self[part].arrival(within: distance, at: moment)
    }

    /// Lets a calendar take the place of the one on the strip, or of none.
    mutating func show(_ calendar: CalendarID, at start: Date, atOnce isAtOnce: Bool) {
        // A calendar that has gone takes no part any more.
        if self[.calendar].state(at: start).value == 0 { calendars = CalendarMotion(at: .empty) }
        calendars.show(calendar, at: start, atOnce: isAtOnce)
    }

    /// Holds one of the numbers under the finger.
    mutating func hold(_ part: Pose.Part, at value: Double) {
        self[part].hold(at: value)
    }

    private subscript(part: Pose.Part) -> Track {
        get { tracks[part.rawValue] }
        set { tracks[part.rawValue] = newValue }
    }
}
