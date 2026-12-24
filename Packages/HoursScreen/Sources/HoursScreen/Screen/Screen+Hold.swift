import Foundation

extension Screen {
    /// Returns the hold of the weeks at a moment, for a strip that goes with a speed of its own, in
    /// weeks per second.
    ///
    /// To this comes the speed that a hand has given it.
    func dial(at moment: Date, speed: Double) -> Dial {
        let pose = motion.pose(at: moment)
        return StripScale(pose, in: room.strip(pose), on: room.pixels)
            .dial(at: abs(speed) + pose.pace)
    }

    /// Returns the place that the strip needs so that it stays where it is seen when a finger takes
    /// hold of it, with no speed, or lets it go with one.
    func place(underFingerAt moment: Date, speed: Double) -> Double {
        dial(at: moment, speed: speed).place(seen: pose(at: moment).week)
    }

    /// Moves the strip with a finger or with its momentum.
    mutating func bring(to week: Double, at moment: Date) {
        let last = motion.pose(at: moment)
        motion.hold(.week, at: week)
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
