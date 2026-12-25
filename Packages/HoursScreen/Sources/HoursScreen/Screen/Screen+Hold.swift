import Foundation

extension Screen {
    /// Returns the hold of the weeks at a moment, for a strip that goes with a speed, in weeks per
    /// second.
    func dial(at moment: Date, speed: Double) -> Dial {
        let pose = motion.pose(at: moment)
        let scale = StripScale(pose, telling: place.day, in: room.strip(pose), on: room.pixels)
        return scale.dial(at: speed)
    }

    /// Returns the place that the strip needs so that it stays where it is seen when a hand lets it
    /// go with a speed.
    func place(goingAt speed: Double, at moment: Date) -> Double {
        dial(at: moment, speed: abs(speed)).place(seen: pose(at: moment).week)
    }

    /// Lets a hand take hold of the strip where it is seen.
    ///
    /// As long as a hand has it, the strip has no speed of its own, however fast the hand is. So
    /// nothing moves under a finger that rests, and nothing goes against one that slows down.
    mutating func takeHold(at moment: Date) {
        let place = place(goingAt: 0, at: moment)
        motion.hold(.week, at: place)
        motion.hold(.pace, at: 0)
    }

    /// Moves the strip with a hand or with its momentum.
    mutating func bring(to week: Double, at moment: Date) {
        let last = motion.pose(at: moment)
        motion.hold(.week, at: week)
        guard touch?.hand == .gone else { return }
        // The scroll view reports ways and no speed. So each way adds to a speed that fades, and
        // while the strip goes evenly this is the speed at which it goes.
        let memory = Design.Hold.memory
        let pace = last.pace + abs(week - last.week) / memory
        motion.hold(.pace, at: pace)
        motion.release(.pace, to: 0, speed: -pace / memory, at: moment)
    }
}

extension StripScale {
    /// Returns the hold of the weeks while the strip goes with a speed, in weeks per second.
    ///
    /// Weeks that are too narrow to be counted do not hold the cursor, and those that run past hold
    /// it less, otherwise the strip would shake.
    func dial(at speed: Double) -> Dial {
        typealias Strip = Design.Strip
        typealias Hold = Design.Hold
        let growth = Strip.growth(frame.width)
        let narrowest = Strip.weekInQuarter.value(at: growth) * Hold.narrowest
        let part = width.part(of: narrowest...Strip.week.value(at: growth))
        return Dial(depth: Hold.depth * part / (1 + speed / Hold.speed))
    }
}
