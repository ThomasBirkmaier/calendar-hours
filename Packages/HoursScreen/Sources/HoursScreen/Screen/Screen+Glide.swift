import Foundation
import HoursCore

extension Screen {
    /// After so many rounds the place of the strip changes no more.
    private static let rounds = 6

    /// Lets the strip glide from the hand that has thrown it to a whole week, or to a whole year
    /// when the hand has pulled one.
    ///
    /// It goes there on its own, as after a step, so nobody has to move it on for each frame. It
    /// sets out with about the speed of the hand and never runs beyond its goal. What a hand has
    /// moved does so also for a person who wants less motion.
    ///
    /// - Parameters:
    ///   - speed: How many points in a second the hand has moved the offset at its end.
    ///   - moment: When it has let go.
    mutating func glide(with speed: Double, at moment: Date) {
        // Two fingers that zoom have the strip for themselves.
        guard let touch, pinchedWidth == nil else { return }
        let reach = Design.Glide.reach * speed
        let way = landing(near: touch.offset + reach, at: moment) - touch.offset
        let time = speed == 0 ? 0 : way / speed
        let memory = time.clamped(to: Design.Glide.memory)
        let weeks = way / scale(at: moment).width
        let hands = held
        self.touch = nil
        if let pull = touch.pull {
            read(pull, after: weeks, at: moment)
            let parts = reducesMotion ? hands : Pose.Part.time
            motion.glide(parts, to: rest, memory: memory, at: moment)
        } else {
            glide(over: direction(at: moment) * weeks, memory: memory, at: moment)
        }
        settle(at: moment)
    }

    /// Lets the strip glide over some weeks.
    private mutating func glide(over weeks: Double, memory: TimeInterval, at moment: Date) {
        let goal = (motion.pose(at: moment).week + weeks).rounded()
        motion.hold(.week, at: place(glidingTo: goal, memory: memory, at: moment))
        motion.hold(.pace, at: 0)
        if !isAway(at: moment) { read(day(in: Int(goal), at: moment)) }
        var pose = rest
        pose.week = goal
        // The month goes along, so that the week under the cursor stays inside its frame.
        let parts: [Pose.Part] = reducesMotion ? [.week] : [.week, .month]
        motion.glide(parts, to: pose, memory: memory, at: moment)
    }

    /// Returns the place from which the strip glides to a week, so that it stays where it is seen.
    ///
    /// The place depends a little on the speed and this on the place, so each round corrects the
    /// last one.
    private func place(glidingTo goal: Double, memory: TimeInterval, at moment: Date) -> Double {
        (0..<Self.rounds)
            .reduce(motion.pose(at: moment).week) { last, _ in
                place(goingAt: (goal - last) / memory, at: moment)
            }
    }

    /// Lets the person read the year to which a pull leads after some more weeks.
    private mutating func read(_ pull: YearPull, after weeks: Double, at moment: Date) {
        let year = motion.pose(at: moment).yearPlace.advanced(by: weeks).nearest
        if year != place.period(.year) { read(pull.day(in: year, today: today)) }
    }
}
